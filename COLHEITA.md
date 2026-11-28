# O que esta casa já aprendeu — crm-akeel

**A caneta:** propor é de qualquer papel; consolidar é do Orquestrador; auditar é do
Revisor na revisão ampla. Número é endereço: nunca é reescrito.

| Categoria | O que entra | Vai para o kit? |
|---|---|---|
| `padrão` | forma que valeria em outro projeto | sim, depois de dois projetos |
| `processo` | mudança de processo feita aqui, com o porquê | não |
| `ferramenta` | script, comando ou configuração que resolveu dor recorrente | não |
| `bug conhecido` | sintoma, causa, conserto, **como reconhecer de novo** | só num pacote de stack |
| `ambiente` | máquina, toolchain, contêiner | só num pacote de stack |

**Herança.** O kit traz regras promovidas e candidatos (`COLHEITA.md` do
time-padrao). Eles não são copiados para cá: entrada desta casa é o que
**aconteceu aqui**. Quando acontecer aqui algo que já é candidato no kit, a entrada
daqui cita o número do kit. É assim que o segundo contexto aparece.

---

## Índice

**`padrão`** — 13, 14, 15, 16
**`processo`** — 1, 2, 3, 4, 5, 11
**`ferramenta`** — 10
**`bug conhecido`** — 6, 7, 8, 9, 17
**`ambiente`** — 10, 12, 18

---

<!-- Modelo de entrada:

### N. `categoria` — título que diz a forma, não o caso

**O que aconteceu (AAAA-MM-DD, máquina):** ...
**Evidência:** commit, arquivo, saída medida.
**Conserto:** ...
**Como reconhecer de novo:** ...
**Kit:** candidato nº X do kit, se for o caso.
-->

### 1. `processo` — a abertura foi feita à mão, sem o plugin instalado

**O que aconteceu (2026-11-24, macOS):** o projeto foi aberto pelo Orquestrador
seguindo o texto de `commands/abrir-projeto.md` do time-padrao, porque os plugins
ainda não estavam instalados na sessão. A estrutura foi copiada do kit (commit
`26927d1`) e conferida: o estudo do Pipedrive copiado inteiro (`diff` das listas de
arquivos vazio) e a spec idêntica à original (`cmp` sem diferença).

**O que isso deixa sem medir:** as pendências P-02 (`${CLAUDE_PLUGIN_ROOT}` no
comando), P-04 e P-05 (filtro do Ponytail por subagente) do kit continuam abertas.
Elas fecham no primeiro despacho com os plugins instalados.

**Ajuste que o kit pode absorver:** o `time.yml` modelo tem `spec: SPEC.md` e
`humano: [SPEC.md, ...]`; quando a spec já existe com outro nome, as duas linhas
mudam juntas, e o comando só fala da primeira.

### 2. `processo` — sabotagem e revisão só em clone de diretório único, fixado no commit

**O que aconteceu (2026-11-24, macOS):** dois Revisores rodaram comandos no repositório real quando o clone sumiu ou o `cd` falhou (frontend ficou em HEAD destacado; um `node_modules/.vitest-cache` apareceu no raiz).
**Conserto:** cada agente cria o próprio diretório (`mktemp -d`), faz `git checkout <commit da story>` e usa `cd … || exit`.
**Como reconhecer de novo:** um agente relata "o clone sumiu" ou o `git status` de um repositório real aparece sujo depois de uma revisão.

### 3. `processo` — o scratchpad é compartilhado entre agentes

**O que aconteceu (2026-11-25):** um Arquiteto apagou `*.log` do scratchpad sem listar antes; podia ter apagado evidência de outro agente.
**Conserto:** nada de curinga no scratchpad; evidência que importa vai para `planning/arquivo/`.

### 4. `processo` — um escritor por repositório por vez; o Revisor da story anterior mede num clone fixado

**O que aconteceu (2026-11-24/25):** o commit de testes vermelhos de uma story quebrou a compilação do `main` do backend enquanto a story anterior era revisada; dois `npm ci` no mesmo `frontend/` se atropelaram.
**Conserto:** QA, Dev e Arquiteto escrevem em série no repositório real (sem worktree: os repositórios de produto são aninhados no raiz, e um worktree do raiz não os leva); Revisor e sabotagens rodam em clone fixado no commit.

### 5. `processo` — medir antes de classificar a gravidade

**O que aconteceu (2026-11-24):** o Orquestrador chamou de "redirecionamento aberto" um achado da 0-19 sem medir; o Revisor mediu e era robustez (o `replaceState` não sai da origem).
**Conserto:** a gravidade de um achado leva a mesma procedência (✅ medido / ⚠️ hipótese) que a evidência.

### 6. `bug conhecido` — Spring Boot 4.2: `server.request.header.forwarded.strategy=native` não existe

**Sintoma:** `No enum constant …ForwardedHeaderStrategy.native` na subida. **Conserto:** `web-server` (o `native` antigo foi absorvido por ele). **Evidência:** `conflitos/qa-0-09-forwarded-strategy.md`, ADR 0003.

### 7. `bug conhecido` — cookie enviado pelo navegador marcado `required: true` no OpenAPI

**Sintoma:** o cliente TS gerado (openapi-typescript) passa a exigir `params.cookie`, e o `tsc` quebra. **Conserto:** `required: false`. **Evidência:** `conflitos/dev-logout-cookie-obrigatorio.md`.

### 8. `bug conhecido` — Keycloak 26 recusa parênteses em nome/sobrenome

**Sintoma:** o login trava em "Update Account Information" (VERIFY_PROFILE), "Value contains invalid character". **Causa:** validador `person-name-prohibited-characters` do perfil padrão. **Conserto:** nomes sem parênteses no realm de teste; `verificar.sh` recusa usuário com `requiredActions` (raiz `11e7a9b`).

### 9. `bug conhecido` — `rclone --checksum` sobre remote `crypt` compara só o tamanho

**Sintoma:** objeto sobrescrito com conteúdo do mesmo tamanho não vai para o backup. **Conserto:** sem `--checksum`. **Evidência:** story 0-03.

### 10. `ambiente` / `ferramenta` — db-scheduler sem `scheduler-name` faz lookup de hostname (5 s no macOS)

**Sintoma:** "Hostname-lookup took 5037ms" em cada contexto do Spring; a suíte do backend foi a 19 min. **Conserto:** `db-scheduler.scheduler-name: ${HOSTNAME:crm}` (backend `c07d095`): 0 lookups, ~4–6 min.

### 11. `processo` — o método praticado nesta casa difere do `TIME.md` em dois pontos

Sem worktree e sem `cherry-pick` (ver 4), e a evidência de sabotagem vai para `planning/arquivo/` e `reviews/`, não para comentário (regra do Pedro, `decisoes §17/§18`). O `/ponytail-debt` do portão procura `shortcut:` em comentários e vai voltar vazio: os atalhos estão nos relatórios e em `planning/arquivo/`. Registrado em `decisoes §27`.

### 12. `ambiente` — o Mac dorme no meio da suíte, e os testes sensíveis a tempo estouram

**O que aconteceu (2026-11-25, macOS):** a primeira rodada da suíte do portão da Onda 0 saiu com exit 1:
`StorageConfigurationRequiredTest[secret-key]` estourou o prazo. O `pmset -g log` mostrou "Idle Sleep" de
17:01:35 a 17:16:54. A segunda rodada, com `caffeinate -i`, saiu com exit 0 (backend 177/177, 8:48 min).
**Evidência:** `planning/ondas/onda-0.md`, "Fechamento", item 2a.
**Conserto:** rodar a suíte do backend com `caffeinate -i` e nunca duas suítes do backend ao mesmo tempo
(e-mail, eventos e armazenamento têm prazos que a carga ou o sono estouram).
**Como reconhecer de novo:** falha de prazo (timeout) num teste de e-mail, evento ou armazenamento, sem
falha de asserção, numa rodada longa; conferir `pmset -g log | grep -i sleep` no intervalo da rodada.
**Nota:** a ⛳ de 25/11 citava esta regra "no `COLHEITA.md`", mas a entrada não existia até esta colheita.

### 13. `padrão` — story que diz "nada" ao dono de um arquivo de build trava o papel que precisa dele

**O que aconteceu (2026-11-24, macOS), duas vezes na mesma onda:**
- 0-06: a story dizia "dev: nada", mas o teste de arquitetura do Arquiteto precisava de três dependências
  no `pom.xml`, que é do Dev. O Arquiteto parou e o Orquestrador despachou o Dev (`516d5f1`).
- 0-07: o DevOps precisava de uma verificação de saúde na imagem, mas o `pom.xml` não tinha servidor web
  nem actuator, e o arquivo não era dele.
**Evidência:** `conflitos/0-06-dependencias-pom.md`, `conflitos/devops-0-07-pom.md`.
**Forma:** com escrita separada por papel, o arquivo de dependências é de um papel só, mas quase toda
story de outro papel pode precisar dele. Se o fatiamento não pergunta "esta story muda o manifesto de
dependências?", o conflito aparece no meio da execução.
**Como reconhecer de novo:** um papel para porque precisa de uma biblioteca nova e o manifesto
(`pom.xml`, `package.json`) não está nos caminhos dele.

### 14. `padrão` — o que só foi dito na conversa some na retomada; o que está na ⛳ volta

**O que aconteceu (2026-11-26/27, macOS):** a sessão de estudo 5 andou em 26/11 (sandbox validada, a conta
de produção é Premium, a regra do Pedro de "nada pode alterar a produção", o plano do Chrome), mas só o
roteiro da sessão foi atualizado; a ⛳ ficou a de 25/11. A retomada fria pelo `/retomar` trouxe o retrato
de 25/11, e o Pedro precisou colar a conversa para o Orquestrador recuperar quatro pontos, entre eles a
regra de segurança da produção.
**Evidência:** ⛳ de 25/11 vs. a de 26/11 em `planning/FILA.md` (raiz `2986963`).
**Conserto:** trabalho fora de onda (estudo, decisão, regra nova do humano) também reescreve a ⛳ no fim da
sessão, e regra de segurança dita pelo humano vai para a ⛳ na hora.
**Como reconhecer de novo:** na retomada, o humano diz "não era isso que tínhamos combinado", ou a data da
⛳ é anterior ao último artefato datado.
**Kit:** segundo contexto do candidato **C9** do kit.

### 15. `padrão` — uma sonda descartável mede o que a leitura da documentação não decide

**O que aconteceu (2026-11-25, macOS):** o critério de CORS da 0-13 parecia impossível pela leitura. O QA
subiu o Garage v2.5.0 num clone com uma implementação descartável e mediu: a origem de fora recebe 403
com `Allow-Origin: *`, mas sem `Allow-Methods`, então o navegador recusa. A medição virou a leitura
aceita do critério.
**Evidência:** `conflitos/qa-0-13-cors.md` (medições e resolução).
**Como reconhecer de novo:** uma discussão sobre o que um componente externo "faz" que só cita
documentação; a saída é medir num clone descartável antes de decidir.
**Kit:** segundo contexto do candidato **C19** do kit.

### 16. `padrão` — antes de qualquer teste num sistema de produção de terceiros, inventariar o que dispara

**O que aconteceu (2026-11-26, macOS):** a parte 2 da sessão 5 (matriz de grupos) seria feita no Pipedrive
de produção da Akeel. O inventário só leitura, feito antes, achou 2 webhooks para o n8n em **todo** evento
de negócio e de pessoa e 21 automações ativas, e nenhuma licença livre para um usuário de teste. O teste
foi dispensado: não havia como isolá-lo.
**Evidência:** `planning/decisoes/2026-11-26-roteiro-sessao-5.md`, parte 1 e parte 2.
**Forma:** num sistema de produção que não é nosso, o primeiro passo é ler as integrações (webhooks,
automações, filas) e as licenças; só com isso se decide se um teste pode ser isolado.
**Como reconhecer de novo:** um plano de teste que cria registros num sistema que outra equipe usa.

### 17. `bug conhecido` — o Garage v2.5.0 põe `Access-Control-Allow-Origin: *` em toda resposta de erro

**Sintoma:** o pré-voo CORS de uma origem não configurada volta com 403 **e** `Allow-Origin: *`; um teste
que confere só a ausência do cabeçalho nunca fecha. **Conserto:** conferir o que o navegador confere
(pré-voo concedido, com a origem em `Allow-Origin` e com `Allow-Methods`). **Evidência:**
`conflitos/qa-0-13-cors.md`.

### 18. `ambiente` — o git responde "Repository not found" quando a credencial do Keychain perdeu o acesso

**O que aconteceu (2026-11-26/27, macOS):** `git push` e `git fetch` nos três repositórios `akeel-dev`
respondem `remote: Repository not found`. O helper é `osxkeychain`, e o usuário salvo não enxerga mais a
organização. O GitHub responde "not found" e não "forbidden" para repositório privado sem acesso.
**Conserto:** renovar a credencial do GitHub no Keychain (ou a permissão do usuário na organização).
**Como reconhecer de novo:** "Repository not found" num repositório que existia ontem; conferir com
`printf "protocol=https\nhost=github.com\n\n" | git credential fill` qual usuário está salvo.

