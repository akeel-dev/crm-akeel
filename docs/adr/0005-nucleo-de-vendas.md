# ADR 0005 — O núcleo de vendas tem os módulos em camadas sem ciclo (portas no módulo de baixo), jOOQ sem geração de código, API em `/api/v1` com Problem Details, um construtor de predicado no `access`, lixeira por operação e log de segurança síncrono

Dono: Arquiteto. Data: 2026-11-30. Estado: aceito pelo humano em 2026-11-30, com D1–D10 (planning/decisoes/2026-11-30.md §3)

Responde à story 1-01. Os nove itens dela estão numerados do mesmo jeito nas seções "Decisão",
"Alternativas consideradas" e "Guardado por".

## Contexto

A Onda 1 (`planning/ondas/onda-1.md`) cria em série, na trilha B, os módulos `identity` (já
existe), `access`, `pipelines`, `deals`, `activities`, `contacts`, `timeline` e `audit` (spec §4.3).
A spec obriga esses módulos a conversar **na mesma transação** em vários pontos:

- a atividade atualiza `deal.next_activity_*` na mesma transação (RF-ACT-01, §7.1);
- ganhar, perder ou excluir o negócio mexe nas atividades abertas (RF-DEA-11, RF-TRS-01);
- excluir etapa ou funil com negócios move ou exclui negócios (RF-PIP-04, RF-TRS-04);
- a etapa aponta para um tipo de atividade (`stage.next_step_activity_type_id`) e para campos do
  negócio (`required_field_keys`);
- `app_user` (de `identity`) aponta para `permission_set` e `visibility_group` (de `access`);
- o negócio cria pessoa e organização (RF-DEA-02) e a nota fixada da perda (RF-DEA-17).

O `ModularityTest` (`ApplicationModules.verify()`) fica vermelho com qualquer ciclo de tipos entre
módulos (sabotagem S-M1, `ModularityTest`, 2026-11-24). O ADR 0002 proíbe evento Spring síncrono
fora de `platform.events` (regra `only_platform_events_uses_the_application_event_publisher`), e o
evento de domínio só é entregue depois do commit, pelo `worker`: **evento não serve** para o que tem
de acontecer na mesma transação.

**Já decidido, que este ADR não reabre:** monólito modular, jOOQ como acesso principal, Flyway,
PostgreSQL real nos testes (ADR 0001; spec §4.2, §12); outbox e entrega pelo `worker` (ADR 0002);
sessão BFF e `GET /api/session` (ADR 0003); "um único construtor de predicado" com paridade
SQL × código (§5.3); UUIDv7, `company_id`, `deleted_at`/`deleted_by`, dinheiro `numeric(14,2)` +
`BigDecimal`, "hoje" no fuso do usuário (§6.1); `/api/v1`, Problem Details, `422` com campos,
dinheiro como string decimal, datas ISO 8601 UTC, cursor (RF-API-01, RF-API-04).

**Este ADR não decide nada de produto.** Onde a forma técnica depende de uma resposta de produto
que a spec não dá, o ADR segue a hipótese escrita em "Perguntas de produto" e não a implementa como
regra nova. Nada aqui toca a parte 3 da sessão 5 (C1–C12, B-012 a B-014, P-19); onde uma story é
"sensível" a uma delas (C3, C8), o ADR segue a spec de hoje. **Onde a forma técnica diverge do texto da
spec**, o ponto está na seção "Desvios da spec", um por um, para o Pedro aceitar ou recusar no aceite.

**Medições desta story** (2026-11-30, máquina do Pedro, macOS, JDK 25.0.5.1, Docker local;
diretório único `…/scratchpad/arq-1-01/`):

| O que | Resultado | Procedência |
|---|---|---|
| Geração de código do jOOQ **sem banco** (`org.jooq.meta.extensions.ddl.DDLDatabase`, `jooq-codegen-maven` e `jooq-meta-extensions` 3.21.9, `sort=flyway`) sobre as migrações `V1`–`V5` do backend em `46e767a` | **Falha** já na `V3__scheduled_tasks.sql`: o DDLDatabase simula no H2, que traduz `text` para `clob` e recusa `primary key` sobre ele (`Feature not supported: "Index on column: ""task_name"" CHARACTER LARGE OBJECT NOT NULL"`) | ✅ execução |
| O mesmo, só com uma migração de amostra da Onda 1 (`citext`, tipo enum, `uuid[]`, `numeric(14,2)`, índice parcial, coluna gerada) | **Falha:** `Feature only supported in pro edition` na coluna `generated always as (…) stored`, que a §6.1 pede para a busca | ✅ execução |
| `jsonb` guarda o zero final de `1234.50` | `select '{"value":1234.50}'::jsonb` → `{"value": 1234.50}`; `->>'value'` → `1234.50` (PostgreSQL 18.7, imagem `postgres:18`) | ✅ execução |
| Coluna gerada `lower(unaccent(title))` | `ERROR: generation expression is not immutable` (mesmo contêiner, com `create extension unaccent`). A §6.1 pede coluna gerada com `unaccent`: é preciso uma função `immutable` própria que chame `unaccent('unaccent'::regdictionary, …)` | ✅ execução |
| O proxy encaminha `/api/v1/...` à `api` sem mudança | `deploy/aplicacao/proxy.conf.template` tem `location /api/` | ✅ leitura |
| Leituras do relógio hoje | `src/main` em `46e767a`: só `OffsetDateTime.now(clock)` em `platform.mail` e `platform.events` (convertido para UTC); nenhum `now()` sem argumento, nenhum `LocalDate` | ✅ leitura (`grep`) |
| Geração de código do jOOQ com PostgreSQL de Testcontainers no build | Não medido | ⚠️ hipótese |

## Decisão

### 1. Módulos e direções de dependência

**Regra geral:** os módulos formam camadas. Quando o módulo de baixo precisa que o de cima faça algo
**na mesma transação**, o de baixo declara uma **porta** (interface Java no pacote base dele) e o de
cima a implementa; o Spring injeta a implementação. A dependência de tipos continua de cima para
baixo, e o `verify()` não vê ciclo. Chamada síncrona por porta, nunca evento, para o que é da mesma
transação; evento de domínio (ADR 0002) só para o que pode acontecer depois.

**API e portas ficam no pacote base de cada módulo** (o que o Spring Modulith expõe por padrão); o
resto fica em subpacotes, que são internos. Nenhum módulo lê ou escreve tabela de outro (item 2).

**A tabela de dependências permitidas** (um módulo só pode depender dos que a linha dele lista;
`platform` entra pelas interfaces nomeadas `ids`, `events`, `jobs`, `storage` e `web`):

| Módulo | Pode depender de | Portas que declara (implementadas por quem está acima) |
|---|---|---|
| `audit` | `platform` | — |
| `access` | `platform` | — |
| `identity` | `access`, `audit`, `platform` | — |
| `activities` | `identity`, `access`, `audit`, `platform` | **item com atividades** (implementada por `deals` e `contacts`): achar o item para quem vê, devolver a subconsulta "ids visíveis" (item 4), receber a nova próxima atividade, receber "houve ação" (`last_action_at`, RF-PIP-06) |
| `timeline` | `identity`, `access`, `audit`, `platform` | **item com notas** (implementada por `deals`): achar o item, ids visíveis, "houve ação", "quem pode editar o item" |
| `contacts` | `activities`, `identity`, `access`, `audit`, `platform` | — |
| `pipelines` | `activities`, `identity`, `access`, `audit`, `platform` | **conteúdo da etapa e do funil** (implementada por `deals`): contar negócios de uma etapa ou funil, mover todos, excluir todos numa operação |
| `deals` | `pipelines`, `contacts`, `activities`, `timeline`, `identity`, `access`, `audit`, `platform` | — |

Ordem topológica: `platform` → `audit`, `access` → `identity` → `activities`, `timeline` →
`contacts` → `pipelines` → `deals`. O grafo está em `docs/arquitetura/modulos.md`, seção "Vai
existir na Onda 1". `data` não nasce nesta onda (item 6). A tabela é um **teto**: estar na linha não
obriga a usar.

**Os pares da story 1-01, resolvidos:**

- **`deals` ↔ `activities`:** `deals` → `activities`. Ganhar, perder, excluir e restaurar chamam a
  API de `activities` direto (listar abertas do negócio; aplicar `keep`/`complete`/`delete` com o
  identificador da operação; restaurar por operação). Quando a próxima atividade de um negócio muda,
  `activities` chama a porta "item com atividades" que `deals` implementa, na mesma transação, e é
  `deals` quem grava `next_activity_*` e emite `deal.next_step_missing` (RF-ACT-11). As sugestões do
  modal (RF-ACT-06, RF-DEA-13) moram em `deals`, que já enxerga a etapa (`pipelines`), os tipos e a
  última atividade concluída (`activities`) e as configurações da empresa (`identity`). A função pura
  do estado do próximo passo (RF-ACT-02, 1-13) mora em `activities` (a usam negócio, pessoa, lead).
- **`pipelines` ↔ `deals`:** `deals` → `pipelines` (etapa do funil, primeira etapa, etapas anteriores
  para o R-031, probabilidade, apodrecimento, `required_field_keys`, próximo passo padrão). Excluir
  etapa ou funil com negócios (1-27) é um caso de uso de `pipelines` que chama a porta "conteúdo da
  etapa e do funil", implementada por `deals` (mover reaproveita a ação de mover da 1-19, com
  `source` próprio se o Dev precisar). **As chaves aceitas em `required_field_keys`** (os campos
  padrão do negócio da hipótese Q3) são um catálogo de `pipelines`, que `deals` lê; com o FLD,
  `pipelines` passa a consultar `fields`. **O tipo de atividade** é de `activities` (§4.3), e
  `pipelines` → `activities` para validá-lo (1-06).
- **`identity` ↔ `access`:** `identity` → `access`. `access` não conhece `app_user`. `identity`
  monta, a cada requisição autenticada, o **`Viewer`** (tipo do pacote base de `access`): id do
  usuário, `company_id`, grupo, conjunto, `is_admin`, ativo, fuso (`ZoneId` de `app_user.time_zone`).
  Todo caso de uso recebe o `Viewer` e o passa a `access`. O convite (1-08) valida grupo e conjunto
  pela API de `access`; a semente da 1-03 cria o grupo raiz e o conjunto Administrador pela API de
  `access`, passando o `company_id`.
- **`company` e `user_preference`** são de `identity` (§4.3: "preferências"). Cada chave de
  `company.settings` é **validada pelo módulo que a usa** (motivo livre e acompanhamento pós-ganho:
  `deals`, que enxerga `activities` para validar o tipo); `identity` só guarda e lê. Assim
  `identity` não depende de `activities`.
- **`deals` → `contacts`** (pessoa e organização mínimas, criadas pelo formulário do negócio, e a
  leitura da busca com o predicado) e **`deals` → `timeline`** (a nota fixada da perda, RF-DEA-17,
  pela API de `timeline`). A nota que zera o apodrecimento (RF-PIP-06) volta para `deals` pela porta
  "item com notas".
- **`audit` (log de segurança):** grava por **chamada síncrona** à API de `audit`, na transação de quem
  age (propagação `REQUIRED`: se a exclusão sofre rollback, a linha do log também). O "acesso não
  liberado" do login (1-03), que não tem transação de negócio, grava numa transação própria. Não usa
  evento de domínio: o log não pode depender do `worker` estar de pé, e o login recusado não é
  evento do catálogo §10.1. Quem grava nesta onda: `identity` (login recusado, convites, redefinição
  de senha, desativação), `deals`, `activities`, `timeline` e `pipelines` (exclusões).

### 2. Acesso a dados: jOOQ **sem** geração de código

- Cada módulo declara **uma vez**, num subpacote interno, as tabelas e colunas que são dele, com o DSL
  do jOOQ (`DSL.table(DSL.name(...))`, `DSL.field(DSL.name(tabela, coluna), SQLDataType...)`), com o
  tipo Java certo: `UUID`, `BigDecimal` para `numeric(14,2)` (nunca `double`), `OffsetDateTime`
  convertido para `Instant` na borda. SQL em texto com parâmetros (`?`), como o `platform` já faz,
  continua permitido onde o DSL atrapalha.
- **Cada tabela tem um módulo dono**, e só ele a nomeia em código. Outro módulo que precise do dado
  usa a API ou a porta do dono. Para filtrar por visibilidade de um item de outro módulo, o dono
  entrega uma **subconsulta jOOQ** pronta ("ids que este `Viewer` vê"), não o nome da tabela.
- Os valores de enum da spec (`status`, `visibility`, `source`…) são `text` com `check`, não tipo
  `enum` do PostgreSQL: sem geração de código, o tipo `enum` obriga a `cast` em toda escrita e leitura.
- A §6.1 pede colunas geradas com `unaccent`; como o `unaccent` não é `immutable` (medido), a migração
  que primeiro precisar (1-12) cria uma função `immutable` própria que o chama com o dicionário
  explícito, e a coluna gerada usa essa função.
- `pom.xml` não muda nesta onda (manifesto da 1-03: nenhuma dependência por causa deste ADR).

### 3. A API interna da SPA (a mesma base da API pública)

- **Prefixo `/api/v1/`** para todo recurso de domínio (RF-API-01). O proxy já encaminha `/api/`
  (medido); nada muda no `deploy/`. **`GET /api/session` e `POST /logout` ficam onde estão:** são da
  sessão BFF (ADR 0003; o `/logout` é do Spring Security e entra no contrato por
  `SecurityConfig.logoutOperation`), não recursos da API pública, e o frontend (`src/session/`), o e2e
  e a homologação os usam. Os campos novos da 1-03 entram em `/api/session`. São as duas únicas
  exceções ao prefixo (desvio D7); o contrato de hoje tem exatamente esses dois caminhos (medido em
  2026-11-30: `paths` de `backend/openapi/openapi.json` = `/api/session`, `/logout`).
- **JSON em `snake_case`**, como os exemplos da spec (`next_step_state`, `open_activities`, `data`
  do evento).
- **Erro:** RFC 9457, `Content-Type: application/problem+json` (UTF-8), com `status`, `title`,
  `detail` (a mensagem em português, que a SPA pode mostrar como está) e a extensão **`code`**
  (estável, minúsculo com ponto, ex.: `permission.denied`, `validation.failed`, `not_found`,
  `deal.closed`). `422` traz também `errors`: lista de `{ "field", "code", "message" }`, com
  `field` no nome do JSON. `type` fica `about:blank` (o `code` é o contrato). A 1-02 já espera
  `{ code, detail }`.
  - `401`: sem sessão, ou sessão de usuário que não está `ACTIVE` (ver item 5);
  - `403` + `permission.denied`: sem permissão (camada 2), com a ação que faltou em `detail`;
  - `404` + `not_found`: o item não existe **ou** quem pede não o vê. As duas respostas são
    idênticas (mesmo corpo, mesmo `code`), e a visibilidade é conferida **antes** da permissão, para
    o `403` não revelar que o item existe;
  - `409`: estado não permite a ação (ganhar fechado, reabrir aberto, convite repetido…);
  - `422`: validação, com `errors`;
  - `5xx`: mensagem genérica em português, sem pilha nem SQL.
- **Onde:** um novo subpacote `br.com.akeel.crm.platform.web` com `@NamedInterface("web")`, com o
  tratador central (`@RestControllerAdvice`) e as exceções que os módulos lançam (não encontrado,
  sem permissão, conflito, validação com campos). Nasce na 1-05.
- **Dinheiro:** na API, o valor é **string decimal** com duas casas, ponto, sem expoente
  (`"1234.50"`), e a moeda vai ao lado (`"currency": "BRL"`). **No `payload` do evento**, o valor é
  número JSON escrito do `BigDecimal` (o `jsonb` preserva `1234.50`, medido) e lido de volta como
  `BigDecimal` (`platform.events` lê números com casas decimais como `BigDecimal`), que é o que a
  1-12 critério 7 testa. O webhook (módulo API, fora da onda) converte para string ao publicar.
- **Datas:** instante em ISO 8601 UTC com `Z`; data sem hora (`expected_close_date`) como
  `AAAA-MM-DD`. O estado do próximo passo e "hoje" vêm calculados pelo backend no fuso de quem pede
  (item 7).
- **Paginação:** coleção que cresce sem limite (negócios, usuários, atividades) responde
  `{ "items": [...], "next_cursor": null | "<opaco>" }`, para que paginar depois não quebre o
  contrato; o cursor é opaco (base64url das chaves de ordenação + `id`). Coleções limitadas por
  natureza (funis, etapas, tipos de atividade, motivos de perda até 100, configurações) são lista
  simples. Implementar o cursor de fato entra na primeira story cuja leitura passar do limite que
  ela fixar; no quadro, a forma é a da 1-13 (critério 8). É um adiamento do RF-API-04 (desvio D8),
  registrado com o gatilho em `docs/arquitetura/atalhos.md`.
- `Idempotency-Key` (RF-API-05) e limite de taxa (RF-API-07): módulo API, fora da onda.

### 4. O predicado único de visibilidade

- **Mora em `access`**, no pacote base. Ele recebe o `Viewer` e as **colunas** do item (id, dono,
  nível, grupo do dono) mais o tipo do item, e devolve uma `org.jooq.Condition`. É genérico (um para
  negócio, pessoa, organização e, depois, lead, produto, projeto): o módulo dono aplica a condição à
  própria tabela, e `access` nunca nomeia tabela de outro módulo. A árvore de grupos (acima e abaixo,
  por CTE recursiva em `visibility_group`) e os seguidores são lidos de tabelas de `access`.
- **O "pode ver?" em código** fica ao lado, em `access`, e recebe o `Viewer` e os mesmos fatos do
  item; é o que o teste de paridade da 1-11 compara com o SQL.
- Administrador: a condição é verdadeira. `Viewer` inativo: falsa (e o pedido nem chega aqui, item 5).
  `EVERYONE`: verdadeira para todo `Viewer` ativo.
- **Item ligado a outro item** (atividade, nota e, depois, arquivo herdam do item, §5.4): o módulo
  da atividade ou da nota compõe a condição com as subconsultas "ids visíveis" que as portas do
  item 1 devolvem. **Atividade sem vínculo** (§5.4: dono, responsável e administradores): também
  é condição montada em `access` ("item pessoal"), para que a regra de visibilidade continue num
  lugar só. Isto segue a §5.4 de hoje; a C3 pode endurecer a herança, numa story nova.
- **`visibility_group_id` do item** guarda o grupo do dono **na última gravação do dono** (criação ou
  troca de dono, 1-12 e 1-22). O predicado usa só essa coluna. Mudar um usuário de grupo não existe
  nesta onda; o que acontece com os itens dele nessa hora é a pergunta de produto 2.
- **Seguidores: uma tabela só**, `follower(entity_type, entity_id, user_id, followed_at)`, dona
  `access`. O nome e as três primeiras colunas são os da genérica da §6.3; o `followed_at` vem do
  `deal_follower` da §6.3, para não perder o dado ao unificar. Ela também serve ao negócio, no lugar
  de uma `deal_follower` separada: o predicado é um só e precisa de uma tabela só. `deals` grava "o
  dono segue" pela API de `access`. O custo é a falta de chave estrangeira em `entity_id`; como nada
  é apagado de vez nesta onda (item 6), não há órfão. **Isto diverge da spec em três pontos** (dono
  `access` em vez de `deals` da §4.3; a genérica no lugar do `deal_follower`; o `followed_at` na
  genérica): desvios D1, D2 e D3.
- A visibilidade de funil (1-31) entra **no mesmo construtor** como mais um termo, quando C4 e C10
  forem respondidas.

### 5. A checagem de permissão (camada 2)

- Em `access`: `exigir(Viewer, chave global)` e `exigir(Viewer, chave por propriedade, dono, grupo do
  dono)`. Passa se `is_admin` (Administrador = tudo, hipótese Q6), senão pelas chaves concedidas em
  `permission_set.flags`. Chave fora do catálogo em código (§5.5) é ignorada (1-05, critério 1).
  Recusa lança a exceção de `platform.web` que vira `403 permission.denied`.
- Escopos: `_any` passa para qualquer dono; `_team` passa quando o grupo do `Viewer` é **igual** ao
  grupo do dono (§5.5, "`_team` = grupo", lido ao pé da letra: nem grupo pai nem filho); `_own` passa
  quando o `Viewer` é o dono. `_team` inclui o próprio dono. **Se o `_team` deve incluir subgrupos é
  pergunta de produto (1)**; hoje os 6 usuários estão num grupo só, então nada muda na prática.
- **Grupo do dono:** para itens com `visibility_group_id` (negócio, pessoa, organização), é essa
  coluna; para atividade e nota, que não a têm, é o grupo atual do `owner_id`. **Quem lê é quem chama
  `exigir`** (`activities` ou `timeline`, que podem depender de `identity`), pela API de `identity`, e
  passa o grupo a `access`. `access` nunca chama `identity`: isso fecharia o ciclo com
  `identity` → `access` (item 1).
- **Usuário `INACTIVE` com sessão aberta:** `identity`, ao montar o `Viewer`, invalida a sessão e
  responde `401` (a SPA vai ao login, que cai no "acesso não liberado", 1-03 critério 5). Não é `403`,
  porque o RF-IAM-04 manda encerrar a sessão.
- Ordem: autenticação (401) → visibilidade (404) → permissão (403) → validação (422) → estado (409).

### 6. Exclusão e lixeira

- Toda tabela que pode ir para a lixeira tem `deleted_at`, `deleted_by` e **`deletion_id uuid null`**:
  o identificador da **operação de exclusão** (UUIDv7 gerado uma vez por pedido). Tudo o que um pedido
  exclui junto recebe o mesmo `deletion_id`. Nesta onda: `deal`, `activity`, `note`, `pipeline`.
- **Restaurar** é `where deletion_id = :operação` em cada módulo envolvido, numa transação: `deals`
  restaura o negócio e chama `activities` e `timeline` com o mesmo identificador. A nota excluída
  sozinha antes tem outro `deletion_id` e não volta (1-26, critério 5); a atividade "mantida" ao
  excluir o negócio não tem `deletion_id`; as atividades excluídas na **perda** (1-21) têm o
  `deletion_id` da perda e não voltam na reabertura (1-21, critério 7).
- **Etapa** não vai para a lixeira (a §6.3 não lhe dá `deleted_at`): é apagada de fato quando nenhum
  negócio a referencia, **inclusive os que estão na lixeira** (chave estrangeira `restrict`); se houver
  algum, a exclusão exige destino e move todos. Efeito na tela: pergunta de produto 4.
- **Funil** vai para a lixeira (`deleted_at` da §6.3, mais `deletion_id`); as etapas ficam. Excluir
  o funil com "excluir os negócios" grava o mesmo `deletion_id` no funil e nos negócios (e no que vai
  junto com eles). Restaurar um desses negócios restaura **a operação** (funil e negócios juntos), pela
  leitura literal do RF-TRS-01; confirmar é a pergunta de produto 3.
- Toda leitura de lista, quadro, busca e contagem filtra `deleted_at is null` no módulo dono.
- **Data de exclusão definitiva** = `deleted_at` + o tempo de lixeira de `company.settings` (30 dias).
- **O módulo `data`** (Lixeira RF-TRS-06, purga) **não nasce nesta onda**. Quando nascer, declara uma
  porta "fonte da lixeira" que cada módulo dono implementa (listar, restaurar, purgar os seus), e a
  purga roda por `platform.jobs`. `data` não terá tabela de item.

### 7. Relógio e fuso

- O único relógio é o bean `Clock` que já existe (`CrmApplication`). Código de negócio lê o instante
  por `clock.instant()`. **"Hoje" é sempre calculado com o fuso de quem vê** (`Viewer`,
  `app_user.time_zone`): `LocalDate.ofInstant(clock.instant(), viewer.zone())`. Nunca
  `LocalDate.now(clock)` e parentes fora de `platform`: eles usam o fuso do relógio (hoje
  `America/Sao_Paulo`) e acertam por acaso para quem está em São Paulo.
- As funções puras (estado do próximo passo, ordem do quadro, apodrecimento, contador) recebem
  `(Instant agora, ZoneId fuso)` como parâmetros. O estado e o contador são calculados na leitura,
  por quem pede (1-13, 1-16); nada é gravado por fuso.
- Datas gravadas em `timestamptz` UTC; `occurred_at` do evento já é UTC (ADR 0002).

### 8. Os gatilhos de `atalhos.md` que a onda dispara

- **`platform.events` com `@NamedInterface("events")`:** na **1-03** (`decisoes §31.6`), como a
  story já diz, com o gêmeo de `platform.openapi` fechado.
- **`platform.web` com `@NamedInterface("web")`:** nasce na **1-05** (item 3).
- **`correlation_id` com `UUID.randomUUID()`: não muda.** Nada exige v7 nele (a §4.4 pede UUIDv7 só
  para o `id`); ninguém ordena nem indexa por ele. Novo gatilho: a primeira story que **propagar** o
  `correlation_id` entre eventos (automações, AUT, ou um pedido que precise ligar os seus eventos).
- **`WorkerEventStaleness` relendo `crm.mode`: não muda.** É um `EnvironmentPostProcessor`, roda antes
  do contexto e não tem bean; hoje lê o mesmo valor que `RunModes`. Novo gatilho: `RunModes` ganhar
  modo novo ou mudar o padrão de `crm.mode`.
- **Números do `payload` como `BigDecimal`** (`reviews/0-12.md` N8): a 1-12 (já é o gatilho
  registrado); a mudança é em `platform.events` (ver "Consequências", 1-12).
- `platform.mail` continua sem `@NamedInterface`: nenhuma story da onda manda e-mail de negócio.

### 9. Guardado por

Ver a seção "Guardado por". Todas as regras novas ficam nas três classes que `comandos.arquitetura`
já roda (`ModularityTest`, `ArchitectureTest`, `StorageConfigTest`): **o `time.yml` não muda**. Nomes
de teste e mensagens sem id de story, ADR ou RF (`decisoes §17`).

## Desvios da spec

Cada linha é um ponto em que a forma técnica deste ADR não segue o texto da spec. A spec é do Pedro:
**cada desvio é aceito ou recusado um por um no aceite (Q11)**. Recusado, vale a coluna "Se recusado",
e o ADR é revisto naquele item antes do QA da story citada. Nenhum desvio muda regra de produto.

| # | A spec diz | O ADR faz | Motivo | Se recusado | Story afetada |
|---|---|---|---|---|---|
| D1 | §4.3: "seguidores" são de `deals` | A tabela de seguidores é de `access` (item 4) | O predicado único (§5.3) mora em `access` e lê seguidores; com a tabela em `deals`, `access` dependeria de `deals` (ciclo com `deals` → `access`) ou cada módulo dono entregaria sua subconsulta de seguidores, e a regra deixaria de estar num lugar só | `deals` é dono de `deal_follower` e entrega a `access` a subconsulta "ids que o `Viewer` segue" por parâmetro do predicado; o mesmo para cada módulo com seguidores | 1-11, 1-12 |
| D2 | §6.2/§6.3: `deal_follower(deal_id, user_id, followed_at)` para o negócio; a genérica `follower` para pessoa, organização, lead e projeto | Uma tabela só, a genérica, também para o negócio | Duas tabelas obrigariam o predicado a conhecer as duas ou a receber uma de fora (ver alternativa do item 4). Custo: sem chave estrangeira em `entity_id` | Duas tabelas, com a consequência de D1 se a `deal_follower` for de `deals` | 1-11, 1-12 |
| D3 | §6.3: `follower(entity_type, entity_id, user_id)` | `follower(entity_type, entity_id, user_id, followed_at)` | Ao unificar (D2), o `followed_at` do `deal_follower` não se perde | A genérica sem `followed_at` (o negócio perde a data em que alguém passou a segui-lo) | 1-11, 1-12 |
| D4 | §6.3: colunas "enum" (`status`, `visibility`, `source`, `priority`) | `text` com `check` (item 2) | Sem geração de código no jOOQ, o tipo `enum` do PostgreSQL obriga a `cast` em toda escrita e leitura. Os valores são os da spec, iguais | Tipo `enum` do PostgreSQL, com o `cast` em cada consulta | 1-03 em diante (toda migração com enum) |
| D5 | §6.1: exclusão por `deleted_at` e `deleted_by` | Mais a coluna `deletion_id` em `deal`, `activity`, `note`, `pipeline` (item 6) | O RF-TRS-01 manda restaurar junto o que foi excluído junto e não o que foi excluído antes (1-26, critério 5); sem identificar a operação, só o instante igual, que é frágil | Restaurar por `deleted_at` igual (ver alternativa do item 6) | 1-21, 1-26, 1-27 |
| D6 | §3.2: `DEA --> ACT`, "B usa A" (atividades usam negócios) | `deals` → `activities`, com porta em `activities` que `deals` implementa (item 1) | Na direção da spec, `deals` precisaria de portas para quase tudo, e `pipelines` → `activities` → `deals` → `pipelines` fecharia ciclo. A ordem de construção da §3.2 se mantém (o negócio nasce antes da atividade) | `activities` → `deals`, com portas em `deals` e mais uma para quebrar o ciclo com `pipelines` | 1-12, 1-16, 1-21 |
| D7 | RF-API-01: versão no caminho (`/api/v1/...`) | `GET /api/session` e `POST /logout` fora de `/api/v1/` (item 3) | São da sessão BFF (ADR 0003, aceito), não da API pública; já existem no contrato, no frontend e no e2e | Mover para `/api/v1/` (muda frontend, e2e e homologação) | 1-03 |
| D8 | RF-API-04: paginação por cursor, sem exceção | Coleções limitadas por natureza respondem lista simples; o cursor das demais entra quando uma leitura passar do limite (item 3) | Funis, etapas, tipos e motivos são poucos (motivos até 100); o envelope `next_cursor` já protege o contrato das coleções que crescem | Cursor em toda coleção desde a 1-05 | 1-05 em diante |
| D9 | RF-API-04: dinheiro como string decimal | No `payload` do evento interno, número JSON lido como `BigDecimal`; na API, string (item 3) | O evento não é a API: o consumidor é Java e a 1-12 (critério 7) testa `BigDecimal`. O webhook converte para string ao publicar | String também no `payload` | 1-12 |
| D10 | Princípio 4 (§0.4): "nada é apagado de imediato" | A etapa sem negócios é apagada de fato (item 6) | A §6.3 não dá `deleted_at` à etapa e a spec não prevê restaurá-la; o princípio tem "exceto quando dito o contrário" | `deleted_at` e `deletion_id` na etapa, restaurável com o funil | 1-27 |

## Alternativas consideradas

| Item | Alternativa | Por que não agora | Gatilho que a faria valer |
|---|---|---|---|
| 1 | **`activities` → `deals`** (a seta da §3.2, "DEA → ACT"), com `deals` declarando portas para ganho, perda, exclusão e página | Obriga portas em `deals` para quase tudo (página, histórico, exclusão) e, como a etapa aponta para o tipo de atividade, fecha o ciclo `pipelines` → `activities` → `deals` → `pipelines`, que exigiria mais uma porta. A §3.2 diz "B usa A" e este ADR inverte a dependência de código entre os dois, mantendo a ordem de construção (desvio D6). E os outros itens com atividade (lead, projeto) também vão depender de `activities`: com a porta no módulo de baixo, a regra é uma só | `activities` precisar de regra de negócio do negócio que a porta não cubra |
| 1 | **Evento síncrono do Spring** entre módulos (o "ouvinte" no mesmo processo) | O ADR 0002 o proíbe fora de `platform.events`, e a entrega pelo registro do Modulith é depois do commit | — (o ADR 0002 fecha) |
| 1 | **Um módulo só para o núcleo** (`deals` com atividades, funis e notas) — a mais barata | Contraria a lista de módulos da §4.3, que o `ModularityTest` impõe | O Pedro mudar a §4.3 |
| 1 | `audit` por **evento de domínio** consumido no `worker` | O log ficaria eventual, dependente do `worker`, e o login recusado não é evento do catálogo | Volume de escrita no log pesar na transação de quem age |
| 2 | **Geração de código pelo `DDLDatabase`** (sem banco) | Medido: falha nas migrações de hoje (`V3`) e a coluna gerada da §6.1 é recurso pago | Uma versão do jOOQ simular o PostgreSQL sem H2 (conferir antes) |
| 2 | **Geração de código contra PostgreSQL de Testcontainers no build** | ⚠️ não medida. Acrescenta um plugin e uma etapa com Docker ao build e ao CI; as classes geradas cobrem todas as tabelas num pacote só, que todo módulo veria (contra a posse de tabela do item 2), a menos de uma execução por módulo; e o código gerado traz comentários, que a `decisoes §17` proíbe se versionado. Os testes de integração com banco real (§12) já pegam nome errado de coluna | Um defeito em produção por nome ou tipo de coluna que o teste de integração não pegou, ou o MIG (muitas tabelas mapeadas de uma vez) |
| 2 | Tipos `enum` do PostgreSQL | `cast` em toda escrita e leitura sem a geração de código | Ligar a geração de código |
| 3 | `GET /api/v1/session` | Muda frontend, e2e e homologação sem ganho: a sessão BFF não é recurso da API pública | O módulo API publicar um "quem sou eu" para clientes de integração |
| 3 | Mensagem de erro traduzida na SPA a partir do `code` (o backend manda só o código) | A spec pede a mensagem em português na API (RF-API-04), e a integração também a lê | — |
| 3 | `403` para item invisível | Revela que o item existe | — (§5.3; story 1-12, critério 9) |
| 3 | Dinheiro como string também no `payload` do evento | A 1-12 (critério 7) testa `BigDecimal` no consumidor; o consumidor interno é Java | O webhook (módulo API) nascer: ele converte na saída; se dois consumidores precisarem de string, rever |
| 3 | Paginar tudo desde já | Funis, etapas e motivos são limitados; o envelope já deixa a porta aberta | A primeira leitura que passar do limite medido |
| 4 | Um predicado por tipo de item | Contraria "um único construtor" (§5.3) | — |
| 4 | **`deal_follower` separada** e a genérica para os demais (o texto da §6.3) | O predicado teria de saber de duas tabelas ou receber a de seguidores do chamador, abrindo um segundo lugar que monta parte do filtro | Volume de seguidores de negócio pedir índice ou chave estrangeira própria |
| 4 | `visibility_group_id` recalculado sempre do grupo atual do dono (sem a coluna) | Junção com `app_user` em toda leitura; a §6.1 já prevê a coluna "quando denormalizado para desempenho" | A pergunta de produto 2 responder que os itens seguem o dono **e** a atualização em massa ficar cara |
| 5 | `_team` com os subgrupos | É leitura de produto (pergunta 1) | Resposta "sim" à pergunta 1 |
| 5 | `403` para usuário inativo com sessão | O RF-IAM-04 manda encerrar a sessão | — |
| 6 | **Tabela de lixeira** (uma linha por operação com a lista de itens) | Duplica o que `deleted_at` + `deletion_id` já dizem; a Lixeira (RF-TRS-06) consulta cada módulo pela porta | A Lixeira precisar de filtro que cruze módulos e ficar lenta |
| 6 | Restaurar pelo `deleted_at` igual (mesmo instante) | Dois pedidos no mesmo microssegundo se misturam; frágil | — |
| 6 | Etapa com `deleted_at` | A §6.3 não a prevê, e a etapa não tem restauração na spec | A Lixeira de funis (RF-TRS-06) precisar restaurar etapa |
| 7 | Trocar o `Clock` para UTC | Não impede o erro (`LocalDate.now(clock)` continuaria usando um fuso que não é o de quem vê); a regra do teste impede | A primeira leitura de data local dentro de `platform` (hoje nenhuma, medido): aí o fuso do relógio passa a mudar comportamento, e UTC o torna explícito |
| 7 | **Um `Clock` por requisição, com o fuso do `Viewer`** (bean de escopo de requisição), para o código chamar `LocalDate.now(clock)` sem passar o fuso | Não existe no `worker` (consumidor de evento e job não têm requisição nem `Viewer`), então o código teria dois jeitos de saber o fuso; e esconde o fuso das funções puras, que a 1-13 e a 1-16 testam com `(Instant, ZoneId)` | Passar `ZoneId` virar ruído em muitas assinaturas fora das funções puras (o Revisor acusar isso em duas stories) |
| 8 | `correlation_id` pelo `IdGenerator` agora | Custo pequeno, mas exige teste e mudança na 1-03 sem requisito que peça | Ver o novo gatilho do item 8 |
| 8 | `WorkerEventStaleness` chamando `RunModes.mode` agora | Idem | Ver o novo gatilho do item 8 |
| 9 | Regra por pacote (`..access..`) via `@ApplicationModule(allowedDependencies)` no `package-info.java` de cada módulo | Fica em `src/main` (Dev) e o Dev a afrouxa no mesmo diff; no teste, a tabela é do Arquiteto | Mudar a tabela virar rotina (mais de uma story por onda pedindo ao Arquiteto uma linha nova): aí vale pôr no `package-info.java` com um teste que o compare com `docs/arquitetura/modulos.md` |
| 9 | **Só o `verify()` que já existe, sem a tabela** (a mais barata) | O grafo da onda é quase uma ordem total, e quase toda dependência proibida já fecha ciclo; mas o `verify()` não pega dependência entre irmãos sem volta (`timeline` → `activities`, `access` → `audit`) nem a de um módulo novo que ninguém pôs na tabela | A tabela mudar em quase toda story sem nunca ter pego um irmão: aí ela custa mais do que guarda, e volta a valer só o `verify()` |

## Guardado por

| Item | Regra | Teste que fica vermelho | Entra na story |
|---|---|---|---|
| 1 | Dependências diretas entre módulos dentro da tabela do item 1; módulo de domínio sem linha na tabela é acusado | `ModularityTest`: compara as dependências diretas que o Spring Modulith calcula para cada módulo com a tabela (dentro do teste). Sabotagem: `pipelines` importando um tipo de `deals` | **1-03** (a tabela inteira da onda; módulos que ainda não existem não têm dependência a conferir) |
| 1 | Sem ciclo, sem acesso a interno | `ModularityTest.modules_verify_without_cycles_or_internal_access` (já existe) | — |
| 1 | `platform.events` exposto; `platform.openapi` fechado | `ModularityTest` (1-03, critério 9) | 1-03 |
| 2 | **Cada tabela é nomeada em código por um módulo só**: para cada `create table <t>` das migrações, no máximo um pacote de topo de `src/main/java` contém `name("<t>"`, `table("<t>"` ou `from|join|into|update <t>` (sem diferenciar maiúsculas). Tabelas que ninguém nomeia (sessão, agendador, registro de eventos) passam | Varredura de texto (como a do `StorageConfigTest`) num teste JUnit de uma das três classes. Sabotagem: `activities` com `update deal set …` | **1-03** (vale sozinha para as tabelas que cada story criar) |
| 2 | jOOQ sem geração de código | Não guardado por teste: ligar a geração exige mudar o `pom.xml` (Dev) e este ADR; o Revisor confere o diff | — |
| 3 | Rotas de domínio em `/api/v1/` | Teste que lê `backend/openapi/openapi.json`: todo caminho começa com `/api/v1/`, salvo a lista **fechada** de exceções escrita no teste: `/api/session` e `/logout` (item 3; os dois únicos caminhos do contrato hoje, medido em 2026-11-30, então a regra nasce verde). Exceção nova muda este ADR antes do teste. Sabotagens: um `@GetMapping("/api/deals")` (vermelho) e tirar `/logout` da lista (vermelho, prova que a lista é lida) | **1-03** |
| 3 | Problem Details, `code`, `404` igual para inexistente e invisível, `422` com `errors`, dinheiro como string, datas UTC | Testes de comportamento de cada story (1-05 critério 2; 1-06 critério 3; 1-12 critérios 8 e 9; 1-19 critério 2) | cada story |
| 3 | Dinheiro nunca em `double`/`float` (§6.1) | `ArchitectureTest`: fora de `br.com.akeel.crm.platform..`, nenhum campo, parâmetro ou retorno do tipo `double`, `float`, `Double` ou `Float`. Sabotagem: `deals` com `double value` | **1-03** |
| 4 | **Só `access` monta predicado de visibilidade:** (a) nenhuma classe fora de `br.com.akeel.crm.access..` lê as constantes do enum de nível de visibilidade de `access` (`OWNER`, `OWNER_GROUP`, `OWNER_GROUP_AND_SUBGROUPS`, `EVERYONE`); quem precisa do padrão pede um método de `access`; (b) nenhum `.java` fora de `access` tem os literais `"OWNER"`, `"OWNER_GROUP"`, `"OWNER_GROUP_AND_SUBGROUPS"` ou `"EVERYONE"`; (c) `follower` e `visibility_group` só em `access` (regra de posse de tabela do item 2) | (a) `ArchitectureTest`; (b) varredura de texto. Sabotagem da 1-11 critério 5: `deals` com `field("visibility").eq("EVERYONE")` e outra com `Visibility.EVERYONE` | **1-11** |
| 4 | Paridade SQL × código | Teste de paridade da 1-11 (QA) | 1-11 |
| 5 | Permissão checada em todo caso de uso | **Não guardado por regra de arquitetura**: não há forma verificável por ArchUnit de saber que um caso de uso pediu a permissão certa. Guarda: o `403` com gêmeo de cada story (rigor completo em USR, IAM e TRS) | cada story |
| 6 | Restaurar só a operação; nunca apagar | Testes da 1-26 (critérios 5 e 7) e da 1-27 | 1-26, 1-27 |
| 7 | **Ninguém lê o relógio do sistema:** em todo `src/main`, nenhuma chamada a `now()` sem argumento de `java.time` (`Instant`, `LocalDate`, `LocalDateTime`, `LocalTime`, `ZonedDateTime`, `OffsetDateTime`), a `Clock.system`, `Clock.systemUTC` ou `Clock.systemDefaultZone` fora de `CrmApplication`, nem a `System.currentTimeMillis`. **"Hoje" só com fuso explícito:** fora de `br.com.akeel.crm.platform..`, nenhuma chamada a `now(Clock)` de `LocalDate`, `LocalDateTime`, `LocalTime`, `ZonedDateTime` ou `OffsetDateTime` | `ArchitectureTest` (duas regras). Verde hoje (leitura do `grep` acima; o Arquiteto mede na 1-03). Sabotagem: `deals` com `LocalDate.now(clock)` | **1-03** |
| 8 | `correlation_id` e `WorkerEventStaleness`: não mudam | — (nada muda; os gatilhos novos estão em `docs/arquitetura/atalhos.md`) | — |

As regras de **1-03** entram com o Arquiteto da 1-03 (caminho `architecture/**` dela) e as de **1-11**
com o da 1-11. Nenhuma outra story da onda precisa do Arquiteto por causa deste ADR: as regras de
posse de tabela e de dependência valem sozinhas à medida que os módulos e as tabelas nascem.

## Consequências para o time

- **`time.yml`: nenhuma mudança.** As regras novas ficam nas três classes de `comandos.arquitetura`.
- **`pom.xml` e `package.json`: nenhuma mudança** por causa deste ADR (manifesto da 1-03: não há
  geração de código).
- **Arquiteto:** 1-03 (regras dos itens 1, 2, 3, 6 e 7 da tabela acima, mais o critério 9 da story,
  com sabotagens no Registro e em `planning/arquivo/1-03-sabotagens.md`); 1-11 (regra do item 4).
  Em cada módulo novo, conferir a linha `[ModularityTest] módulos detectados` com
  `docs/arquitetura/modulos.md`.
- **Dev:** API e portas no pacote base do módulo; o resto em subpacotes. O `Viewer` é montado por
  `identity` e passado a todo caso de uso. `platform.web` nasce na 1-05.
- **Planejador, story 1-01 ("Objetivo"):** ela fala em "nove módulos de domínio" e lista `data`; nesta
  onda nascem oito (`identity` já existe, mais `access`, `pipelines`, `deals`, `activities`,
  `contacts`, `timeline`, `audit`), porque `data` (Lixeira e purga) fica fora da onda, como a
  `onda-1.md` já diz (item 6; `reviews/1-01.md` N6).
- **Planejador: caminhos que as stories não declaram** (critério 4 da 1-01; ajustar antes do QA de
  cada uma). A causa comum: pela posse de tabela (item 2), quem consome um dado acrescenta a API
  Java ao **módulo dono**, e a story consumidora nem sempre lista esse módulo.
  - **1-05:** `…/identity/**` (o `Viewer` recusa `INACTIVE` com `401` e invalida a sessão, critério 5).
  - **1-08:** `…/access/**` (ler grupo e conjunto por id, e os nomes para a lista, critérios 1 e 8),
    se a 1-03 ou a 1-05 não deixarem essa leitura pronta.
  - **1-12:** `…/platform/events/**` (o `payload` lido com `BigDecimal`, critério 7);
    `…/pipelines/**` (funil e etapas para o negócio: primeira etapa, etapas anteriores, etapa do funil),
    se a 1-06 não a deixar pronta; `…/identity/**` (o padrão de visibilidade e o tempo de lixeira de
    `company.settings`), se a 1-03 não o expuser; `…/access/**` ("o dono segue"), se a 1-11 não
    expuser seguir e deixar de seguir.
  - **1-13:** `…/pipelines/**` (apodrecimento, probabilidade da etapa e `deal_probability_enabled`),
    se a 1-12 não deixar pronto.
  - **1-16:** `…/contacts/**` (a porta "item com atividades" para pessoa e organização, e
    `next_activity_*` delas, que o RF-ACT-01 pede); `…/access/**` (a condição do "item pessoal":
    atividade sem vínculo); `…/pipelines/**` (próximo passo padrão da etapa, para as sugestões), se
    ainda não exposto.
  - As demais (1-04, 1-06, 1-09, 1-11, 1-19 a 1-22, 1-26, 1-27 e as de frontend) cabem nos caminhos
    que declaram, desde que "o módulo de `activity_type`" (1-06) e "o lugar das funções puras" (1-13)
    sejam lidos como `…/activities/**`, "o tratamento de erro comum" (1-05) como
    `…/platform/web/**`, e "a preferência e a empresa" (1-20) como `…/identity/**`.
- **`security_log` é de `audit`** (regra de posse de tabela): só `audit` o escreve, e a consulta
  (RF-TRS-08, fora da onda) também será de `audit`.

## Perguntas de produto (para o Pedro, pelo Orquestrador)

O ADR segue a hipótese de cada uma; a forma técnica não muda com a resposta, só a regra.

1. **`_team` inclui os subgrupos?** Um usuário com `deal.edit_team` no grupo A pode editar negócios de
   donos do grupo B, filho de A? Hipótese: **não** (§5.5, "`_team` = grupo", ao pé da letra). Story:
   1-05 (critério 3). Hoje sem efeito (todos num grupo só).
2. **Quando um usuário muda de grupo, os itens dele vão junto?** (Quem via pelo grupo antigo deixa de
   ver.) Hipótese: **sim**, os itens seguem o dono. Não acontece nesta onda (não há troca de grupo);
   precisa de resposta antes do RF-USR-02 ou da 1-30.
3. **Restaurar um negócio excluído junto com o funil dele** (1-27, "excluir os negócios"): restaura a
   operação inteira (o funil e todos os negócios excluídos com ele) ou é recusado até existir a
   Lixeira? Hipótese: **restaura a operação inteira** (RF-TRS-01 ao pé da letra). Story: 1-27
   (critério 5), 1-28 (o aviso na tela).
4. **Etapa cujos negócios estão todos na lixeira** conta como "com negócios" (exige destino, e os da
   lixeira também são movidos)? Hipótese: **sim**. Story: 1-27 (critério 1), 1-28.
5. **Quem pode excluir uma nota** (1-26, critério 6)? Hipótese: o autor, quem tem `deal.edit` no
   escopo sobre o negócio da nota, e o administrador.
6. **Atividade: quem é o "dono" para `activity.edit_own` e `activity.delete_own`**, o `owner_id` (quem
   criou) ou também o `assignee_id` (o responsável)? Hipótese: **os dois** (o responsável conclui e
   edita as dele). Story: 1-16 (critério 8), 1-26.
