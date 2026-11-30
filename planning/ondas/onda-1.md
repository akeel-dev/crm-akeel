# Onda 1 — Uma pessoa convidada da Akeel entra, monta um funil, cria e trabalha negócios no quadro até ganhar, perder ou excluir, com permissão e visibilidade aplicadas no backend

Dono: Planejador. Data: 2026-11-28. Spec lida: `especificacao-crm-akeel-v1.1.md` (**v1.2**; o nome
do arquivo não mudou), §0, §2, §3.1, §3.2, §4.3, §4.4, §5 inteira, §6.1, §6.3, §7 inteira, §8.1,
§8.5 a §8.7, §9.1, §9.17, §9.20, §10.1, §10.2 (RF-API-04), §11, §12, §13, §14.1, Apêndices A e B;
`pipedrive/` (screens S-001 a S-004, components C-001 a C-008, flows FL-001 a FL-004,
`clone/parity.md`, `data-model/permissions.md`, `sessao-5/`). Também: `planning/roteiro.md`
(passo 5), `planning/FILA.md` (⛳ de 26/11 e "Notas que a Onda 1 precisa herdar" de 25/11),
`planning/decisoes/2026-11-24.md` (§10, §17, §18, §27, §30, §31),
`planning/decisoes/2026-11-26-roteiro-sessao-5.md` (partes 1 e 3), `docs/adr/0001` a `0004`,
`docs/arquitetura/modulos.md` e `atalhos.md`, `SISTEMA.md` (portão da Onda 0), `COLHEITA.md`
(entradas 4, 12 e 13), `planning/ondas/onda-0.md` ("Fechamento"). O "sim" do Pedro para começar:
27/11, reconfirmado em 28/11 (relatado pelo Orquestrador no despacho).

**Revisão de 2026-11-30 (Planejador):** stories ajustadas ao **ADR 0005**
(`docs/adr/0005-nucleo-de-vendas.md`), aceito pelo Pedro em 30/11 com os desvios D1–D10 e as 6
perguntas de produto com hipótese (`planning/decisoes/2026-11-30.md §3`); hipóteses Q1–Q10 e Q13
aceitas (§1); `reviews/1-01.md` N3 e N6. A 1-02 estava congelada (QA despachado) e não mudou. Ver
"ADR 0005 na onda", abaixo da tabela de colisão.

## Objetivo

No fim da onda existe, e não existia antes:

- **IAM:** a empresa e o usuário do CRM (`company`, `app_user`); o primeiro administrador por
  configuração; o vínculo do `sub` no primeiro login; "acesso não liberado" para quem não foi
  convidado, com registro no log de segurança; convite, reenvio, cancelamento, redefinição de senha
  e desativação pela Admin API do Keycloak (conta de serviço `crm-api`), e a tela de usuários para
  isso.
- **USR (só o que não depende da parte 3 da sessão 5):** os conjuntos de permissões com a checagem
  em todo caso de uso (camada 2 da §5.3), o conjunto **Administrador** e um grupo raiz, e o
  **construtor único do predicado de visibilidade** (4 níveis, árvore de grupos, seguidores,
  administradores) com os testes de paridade da §5.3.
- **PIP:** o editor de funil (S-003) e a exclusão de etapa e de funil.
- **DEA:** criar negócio (com pessoa ou organização mínimas, criadas pelo próprio formulário), a
  página do negócio (S-002), mover de etapa e de funil, ganho, perda, reabertura.
- **ACT:** o formulário de atividade (C-003), a regra da próxima atividade (modal), o estado do
  próximo passo e o contador da navegação.
- **BRD:** o quadro (S-001): ordenação padrão, valor ponderado, apodrecimento, negócios fechados,
  arrastar com as quatro zonas.
- **TRS:** a exclusão de negócio, atividade, nota, etapa e funil, com a restauração do negócio pela
  página dele.
- Os eventos de domínio dessas ações gravados na `outbox_event` (§10.1), e o ponta a ponta dos
  fluxos FL-001 a FL-004.

**Fato medido que orienta a onda** (`decisoes/2026-11-26-roteiro-sessao-5.md`, parte 1): na produção
atual do Pipedrive, os 6 usuários são Administrador, num grupo só, sem conjuntos personalizados. Por
isso a onda entrega o conjunto Administrador e um grupo raiz, que bastam para os 6, e deixa os
conjuntos Gestor, Vendedor e Visualizador, a tela de conjuntos e a visibilidade de funil para quando
a parte 3 for respondida. **Isto não é decisão sobre a parte 3**: os testes da onda exercitam
conjuntos e grupos arbitrários criados no próprio teste.

**Não nasce nesta onda:** CON (além do mínimo), FLD, VIE, LEA, NOT, PRD e o resto da §3.1; as
visões de lista, previsão e arquivo; a lista e o calendário de atividades; a Lixeira (RF-TRS-06),
a purga e a auditoria por campo; o tempo real (RF-UI-05). Ver "Cobertura".

## Stories

| Id | Story | Trilha | Papéis | Requisitos da spec | Rigor | Depende de | Bloqueada por |
|---|---|---|---|---|---|---|---|
| 1-01 | ADR 0005: os módulos do núcleo sem ciclo, o jOOQ, a API interna, o predicado único, a lixeira e o log de segurança | R | arquiteto | §4.3, §4.4, §5.3, §6.1, §7.10, RF-API-04, §12; ADR 0001 | leve | — | — (aceito pelo Pedro em 30/11, com D1–D10; Q11 respondida) |
| 1-02 | Tela de erro geral com nova tentativa, sessão relida, casca com navegação | F | qa, dev | RF-UI-08, RF-UI-09, RF-UI-07; `decisoes §30.4`; `reviews/0-19.md` N6, N7 | leve | — | — |
| 1-03 | Só entra quem foi convidado: empresa, usuário, primeiro administrador, vínculo no primeiro login, log de segurança | B | arquiteto, qa, dev | RF-IAM-03, §5.2 (vínculo), §6.3 `company`/`app_user`/`visibility_group`/`permission_set`, D-01, D-08, D-09, RF-SEC-05 (parcial), §10.1 `user.activated`, RF-UI-04 (origem do fuso); `decisoes §31.5`, `§31.6` | **completo (IAM)** | 1-01 | — (Q1, Q5, Q6 aceitas; ADR 0005 aceito, D4, D7) |
| 1-04 | Ambiente local e homologação com o primeiro administrador, a conta de serviço e os cabeçalhos de segurança | R | devops | RF-SEC-02, RF-SEC-03, RF-IAM-02 (segredo), §4.5 | **completo (IAM)** | 1-03 | — |
| 1-05 | O backend checa o conjunto de permissões em todo caso de uso e explica a recusa em português | B | qa, dev | §5.3 camada 2, §5.5 (chaves e escopos), RF-API-04 (Problem Details), RF-UI-08 | **completo (USR)** | 1-03 | — (pergunta de produto 1 do ADR 0005 com a hipótese) |
| 1-06 | Funis e etapas no backend: criar com os padrões, editar, reordenar, duplicar, validar | B | qa, dev | RF-PIP-01, RF-PIP-02 (exceto visibilidade), RF-PIP-05 (configuração), RF-PIP-07, RF-PIP-08, §6.3 `pipeline`/`stage`/`activity_type`, T-041, T-042 | leve | 1-05 | — |
| 1-07 | Editor de funil (S-003) | F | qa, dev | RF-PIP-01, RF-PIP-02 (exceto visibilidade), RF-PIP-07, §8.6, T-041, T-042 | leve | 1-06, 1-02 | — |
| 1-08 | Convidar, reenviar, cancelar convite e redefinir senha pela Admin API | B | qa, dev | RF-IAM-01, RF-IAM-02 (sem a sincronia de `/Perfis/*`), RF-IAM-05, RF-USR-01 (lista, API), RF-SEC-05 (convites), §10.1 `user.invited` | **completo (IAM)** | 1-05 | — (a sincronia de `/Perfis/*` é a 1-30) |
| 1-09 | Desativar um usuário: Keycloak desligado, sessões encerradas, histórico preservado | B | qa, dev | RF-IAM-04 (sem o assistente RF-USR-08), §10.1 `user.deactivated`, RF-SEC-05 | **completo (IAM)** | 1-08 | — |
| 1-10 | Tela de usuários: listar, convidar, reenviar, cancelar, redefinir senha, desativar | F | qa, dev | RF-USR-01 (sem editar e reativar), RF-IAM-01, RF-IAM-04, RF-IAM-05 | **completo (IAM)** | 1-09, 1-07 | — (editar: 1-30; reativar: 1-33) |
| 1-11 | Um único predicado de visibilidade, igual ao "pode ver?" em código | B | arquiteto, qa, dev | §5.3 (regra de implementação), §5.4 (sem visibilidade de funil), §6.1 (visibilidade), §12 (paridade de visibilidade), RF-USR-06 (só a tabela e a regra; tabela `follower` genérica em `access`, ADR 0005 D1–D3) | **completo (USR)** | 1-05 | — (funil: 1-31) |
| 1-12 | Criar negócio, com pessoa ou organização criadas pelo próprio formulário | B | qa, dev | RF-DEA-01, RF-DEA-02 (sem RF-CON-06), RF-DEA-03 (sem campos personalizados), §6.3 `deal`/`deal_stage_history`/`person`/`organization` (mínimos) e "o dono segue" na `follower` genérica de `access` (ADR 0005, D1–D3, no lugar de `deal_follower`), R-031, §10.1 `deal.created`/`person.created`/`organization.created`, T-037, T-038, T-039; `reviews/0-12.md` N8 | leve | 1-06, 1-11 | — |
| 1-13 | O quadro no backend: colunas, ordem padrão, estado do próximo passo, valor ponderado, apodrecimento, fechados | B | qa, dev | RF-ACT-02, RF-BRD-01, RF-BRD-04, RF-BRD-06, RF-PIP-05, §12 (unitário), T-001 a T-005, T-007 a T-009 | leve | 1-12 | — |
| 1-14 | O quadro (S-001) | F | qa, dev | §8.1 (barra, colunas, card C-001, indicador C-002), RF-BRD-04, RF-BRD-06, RF-BRD-07, RF-PIP-05, RF-UI-07, Q-004, T-001, T-007 a T-009 | leve | 1-13, 1-10 | — |
| 1-15 | Novo negócio pelo quadro: selo NOVA, padrões, confirmação e o card no topo | F | qa, dev | RF-DEA-01 a RF-DEA-04, RF-BRD-02 (mudança do próprio usuário), C-007, T-006 (parcial), T-037 a T-040 | leve | 1-14, 1-12 | — |
| 1-16 | Atividades no backend: criar, editar, concluir, a próxima atividade, as sugestões, o contador e a agenda do dia | B | qa, dev | RF-ACT-01, 02, 06, 09, 11, 13, 16 (sem recorrência e campos personalizados), RF-PIP-06 (atividade concluída), §6.3 `activity`/`activity_participant`, §5.4 (atividades), §10.1 `activity.*`, `deal.next_step_missing`, T-012, T-016, T-019 | leve | 1-13 | — (Q4 aceita; ADR 0005: D6, pergunta de produto 6 com a hipótese) |
| 1-17 | Formulário de atividade (C-003) e popover do card | F | qa, dev | RF-ACT-07, RF-ACT-16, RF-BRD-05, RF-DEA-05, T-010, T-017 | leve | 1-16, 1-15 | — |
| 1-18 | Concluir atividade: risca, ou abre "Agendar próxima atividade"; contador na navegação | F | qa, dev | RF-ACT-03, 04 (popover e Foco), 05, 06, 08, 13, RNF-04, RF-BRD-02, T-012 a T-016, T-018 | leve | 1-17 | — |
| 1-19 | Mover de etapa (com campos obrigatórios) e de funil; barra de etapas | B | qa, dev | RF-DEA-06 a RF-DEA-09, RF-PIP-06 (mudança de etapa), RF-API-04 (`422`), §10.1 `deal.stage_changed`/`deal.pipeline_changed`, T-030, T-031 | leve | 1-16 | — (Q3 aceita) |
| 1-20 | Motivos de perda, configurações da empresa e a preferência de celebração | B | qa, dev | §6.3 `lost_reason`/`company.settings`/`user_preference`, RF-DEA-13 (configuração), RF-DEA-16 (configuração), RF-DEA-12 ("não mostrar novamente"), §5.5 `metadata.manage` | leve | 1-05 | — |
| 1-21 | Ganho, perda e reabertura no backend, com a pergunta sobre atividades abertas | B | qa, dev | RF-DEA-10, 11, 13, 14, 15, 16, 17, §6.3 `note` (mínima), §10.1 `deal.won`/`lost`/`reopened`, `note.created`, T-022, T-024 a T-029 | leve | 1-20, 1-19 | — |
| 1-22 | A página do negócio no backend: detalhe, edição na página, troca de dono, Foco e Histórico | B | qa, dev | §8.5, RF-DEA-18, RF-ACT-10, §5.5 `deal.edit_*`/`deal.changeOwner_*`, §10.1 `deal.updated`/`deal.owner_changed`, T-020, T-021 | leve | 1-21 | — (C8: provisório) |
| 1-23 | A página do negócio (S-002), a barra de etapas (C-006) e arrastar entre etapas | F | qa, dev | §8.5, RF-DEA-06 a 09, 18, 19, RF-ACT-04 (Foco), RF-ACT-05, RF-ACT-10, §8.1 (arrastar entre colunas), T-015, T-020, T-021, T-030, T-031 | leve | 1-22, 1-18 | — |
| 1-24 | Configurações: motivos de perda e regras da empresa | F | qa, dev | RF-DEA-13 e RF-DEA-16 (configuração), `metadata.manage` | leve | 1-20, 1-23 | — |
| 1-25 | Ganho, perda e reabertura na tela; zonas Ganho, Perdido e Mover para | F | qa, dev | RF-DEA-10 a 17, C-004, C-005, §8.1 (R-011, parte), T-011 (parte), T-022 a T-029 | leve | 1-21, 1-24 | — |
| 1-26 | Excluir negócio, atividade e nota para a lixeira; restaurar o negócio pela página | B | qa, dev | RF-TRS-01, RF-TRS-02, RF-TRS-03, Q-002 (com o negócio), RF-SEC-05 (exclusões), §10.1 `deal.deleted`/`restored`, `activity.deleted`, `note.deleted`, T-032 a T-034 | **completo (TRS)** | 1-22 | — (Q7 aceita; ADR 0005: D5, perguntas de produto 5 e 6 com a hipótese) |
| 1-27 | Excluir etapa e funil, com escolha explícita do destino dos negócios | B | qa, dev | RF-PIP-03, RF-PIP-04, RF-TRS-04, Q-005, T-035, T-043 | **completo (TRS)** | 1-26 | — (ADR 0005: D5, D10, perguntas de produto 3 e 4 com a hipótese) |
| 1-28 | Exclusão na tela: diálogos, página do negócio excluído, Restaurar, zona Excluir | F | qa, dev | RF-TRS-01 a 04, C-008, Q-005 (aviso), §8.1 (zona Excluir), T-011 (resto), T-032 a T-035, T-043 | **completo (TRS)** | 1-27, 1-25 | — |
| 1-29 | Ponta a ponta: FL-001 a FL-004 e o login só para convidados | F | qa, dev | §12 (ponta a ponta), FL-001 a FL-004, RF-IAM-03, RNF-11 (parcial) | leve | 1-28, 1-04 | — |
| 1-30 | Conjuntos Gestor, Vendedor e Visualizador; sincronizar `/Perfis/*`; trocar o conjunto de um usuário | B + F | qa, dev | RF-IAM-02 (sincronia), §5.5 (conjuntos padrão), RF-USR-01 (editar), D-09 | **completo** | 1-10 | **P-19, C5, C7** (C6 sensível) |
| 1-31 | Visibilidade de funil por grupo | B + F | qa, dev | RF-USR-04, RF-PIP-02 (último item), §5.4 (funil), §9.1 (critério do funil) | **completo** | 1-14, RF-USR-02 (onda seguinte) | **C4, C10** |
| 1-32 | "Visível para" editável e o padrão da empresa configurável | B + F | qa, dev | RF-USR-05, §5.4 (padrão), T-046 | **completo** | 1-23 | **C2, C5** |
| 1-33 | Reativar um usuário | B + F | qa, dev | RF-USR-01 (reativar) | **completo** | 1-10 | **C12** |
| 1-34 | A tela esconde o que o usuário não pode fazer e se atualiza quando o conjunto muda | F (+ B) | qa, dev | RF-UI-08 (complemento), §5.3 | **completo** | 1-28 | **C11, B-012** |

**As stories 1-30 a 1-34 são rascunhos bloqueados.** Ficam escritas para mostrar o que espera cada
decisão. O QA delas não é despachado antes da resposta do Pedro **e** da atualização da spec pelo
Orquestrador (`roteiro-sessao-5.md`, "Depois"); o Planejador as reescreve nesse momento (elas ainda
não congelaram) e as divide em back e front. 1-31 também espera a tela de grupos (RF-USR-02), que
não é pré-requisito do núcleo e fica para a onda seguinte.

**Ciclo por papel.** Stories com `qa` seguem QA → Dev → Revisor. 1-01 é do Arquiteto → Revisor. 1-04
é do DevOps → Revisor, com o comando da story. Onde a story tem `arquiteto` ao lado do `qa`, os dois
trabalham juntos em arquivos diferentes e fazem commit em sequência (`decisoes §27`).

**Manifesto de dependências (`COLHEITA.md` 13).** Toda story diz, em "Manifesto", se muda o
`backend/pom.xml` ou o `frontend/package.json`. Os dois são do **Dev**, mesmo quando quem precisa é o
QA ou o Arquiteto: nesse caso o Dev entra primeiro só com a dependência, antes do QA. As previstas:
~~1-03 (jOOQ codegen, se o ADR 0005 decidir)~~ (*substituído em 2026-11-30:* o ADR 0005 decidiu jOOQ
sem geração de código; nenhuma mudança no `pom.xml` por causa dele), 1-07 (`react-hook-form`, `zod`, `@hookform/resolvers`,
`@dnd-kit/*`), 1-14 e 1-17 (componentes Radix que faltarem, ex.: `@radix-ui/react-popover`). Nenhuma
outra é prevista; se aparecer, o papel abre `conflitos/<papel>-<story>-manifesto.md`.

**Contrato entre os repositórios.** A story de backend que muda a API termina com
`backend/openapi/openapi.json` atualizado. A cópia para `frontend/openapi/openapi.json`
(`npm run copy:api`) é o **primeiro passo do Dev** da próxima story de frontend que consome o
contrato, num commit só da cópia, **antes** do QA dela (os testes do QA precisam dos tipos gerados).
Entre esses dois momentos o `cmp` da `comandos.suite` fica diferente, e isso não é vermelho de story:
as stories de backend verificam com `suite_backend`; o `cmp` é exigido nas stories de frontend e no
portão.

**Regra do humano para todas as stories (`decisoes §17`, `§18`):** código novo sem comentário de
nenhum tipo e sem id de story, ADR, RF ou review em código, strings ou nomes de teste. Sabotagens,
gêmeos e atalhos vão para o relatório do papel, o Registro da story e `planning/arquivo/`.

**Rigor completo (IAM, USR, TRS):** evidência com procedência (✅ execução, ✅ leitura, ⚠️ hipótese);
todo teste novo com o ritual de sabotagem registrado no Registro e em
`planning/arquivo/<id>-sabotagens.md` (não em comentário, `decisoes §27`); checagem por ausência
sempre com gêmeo por presença; revisão ampla no fim da onda.

## Tabela de colisão

**Regra (`decisoes §10`, `§27`; `COLHEITA.md` 4 e 12):** paralelo só **entre** repositórios; **em
série dentro** de cada um (um escritor por repositório por vez). Três trilhas: **R** (raiz), **B**
(backend), **F** (frontend). Além disso, **a suíte do backend é um recurso exclusivo**: nunca dois
`suite_backend` ao mesmo tempo, nem o do Dev da story seguinte junto com o do Revisor da anterior no
clone fixado, nem junto com a homologação local da 1-04 ou o e2e da 1-29 (que sobem o backend), e
sempre com `caffeinate -i`. O Orquestrador serializa a suíte; `teste_unico` pode rodar junto.

| Trilha | Ordem (em série) |
|---|---|
| **R (raiz)** | 1-01 → 1-04 |
| **B (backend)** | 1-03 → 1-05 → 1-06 → 1-08 → 1-09 → 1-11 → 1-12 → 1-13 → 1-16 → 1-19 → 1-20 → 1-21 → 1-22 → 1-26 → 1-27 |
| **F (frontend)** | 1-02 → 1-07 → 1-10 → 1-14 → 1-15 → 1-17 → 1-18 → 1-23 → 1-24 → 1-25 → 1-28 → 1-29 |

A trilha B é o caminho crítico (15 stories). A F anda um passo atrás, porque cada story de tela
espera o contrato da story de backend dela.

Rodadas sugeridas (na mesma linha, podem rodar juntas):

| Rodada | R | B | F | Em paralelo | Observação |
|---|---|---|---|---|---|
| 1 | 1-01 | — | 1-02 | 2 | B esperava o ADR 0005 aceito (aceito em 30/11) |
| 2 | — | 1-03 | (1-02, se não fechou) | 1–2 | 1-03 tem Arquiteto (módulos novos e `@NamedInterface`) e QA juntos; o Arquiteto commita também no raiz (`SISTEMA.md`, `modulos.md`), por isso R fica parada |
| 3 | 1-04 | 1-05 | — | 2 | 1-04 sobe a homologação: não junto com o `suite_backend` da 1-05 |
| 4 | — | 1-06 | — | 1 | F espera o contrato de funis |
| 5 | — | 1-08 | 1-07 | 2 | |
| 6 | — | 1-09 | — | 1 | |
| 7 | — | 1-11 | 1-10 | 2 | 1-11 tem Arquiteto (regra do predicado único) e QA juntos |
| 8 | — | 1-12 | — | 1 | |
| 9 | — | 1-13 | — | 1 | |
| 10 | — | 1-16 | 1-14 | 2 | |
| 11 | — | 1-19 | 1-15 | 2 | |
| 12 | — | 1-20 | 1-17 | 2 | |
| 13 | — | 1-21 | 1-18 | 2 | |
| 14 | — | 1-22 | — | 1 | 1-23 espera a 1-22 |
| 15 | — | 1-26 | 1-23 | 2 | |
| 16 | — | 1-27 | 1-24 | 2 | |
| 17 | — | — | 1-25 | 1 | |
| 18 | — | — | 1-28 | 1 | |
| 19 | — | — | 1-29 | 1 | sobe backend e frontend: nada do backend roda junto |

**No máximo 2 stories em paralelo** (3 só se a 1-04 coincidir com uma B e uma F, o que a regra da
suíte desaconselha). Das 19 rodadas, 10 têm 2 stories; 9 têm 1.

**Se uma B atrasar:** 1-20 só depende de 1-05 e pode subir na trilha B (logo depois de 1-09, por
exemplo) se 1-12 a 1-19 emperrarem; a série continua sendo uma story por vez. 1-08 e 1-09 (convite e
desativação) também podem trocar de lugar com 1-11 e 1-12, se o Orquestrador quiser o negócio antes
do convite; nesse caso 1-10 desce na trilha F.

**Arquivos que mais de uma story toca (sempre na mesma trilha, nunca juntas):**
`backend/src/main/resources/db/migration/**` (toda B); `backend/openapi/openapi.json` (toda B com
API); `frontend/openapi/openapi.json` e `frontend/src/api/schema.ts` (toda F que consome contrato);
`backend/src/main/java/br/com/akeel/crm/access/**` (1-03, 1-05, 1-08, 1-11, 1-12, 1-16, 1-22, 1-30 a
1-32); `…/identity/**` (1-03, 1-05, 1-08, 1-09, 1-12, 1-13, 1-16, 1-20, 1-22, 1-26, 1-27);
`…/deals/**` (1-12, 1-13, 1-16, 1-19, 1-20, 1-21, 1-22, 1-26, 1-27); `…/pipelines/**` (1-06, 1-12,
1-13, 1-16, 1-19, 1-27); `…/activities/**` (1-06, 1-13, 1-16, 1-21, 1-22, 1-26); `…/contacts/**`
(1-12, 1-16, 1-22); `…/timeline/**` (1-21, 1-22, 1-26); `…/audit/**` (1-03, 1-08, 1-09, 1-26, 1-27);
`…/platform/events/**` (1-03, 1-12); `…/platform/web/**` (1-05); o `ArchitectureTest` e o
`ModularityTest` (1-03, 1-11). *Atualizado em 2026-11-30* pelos caminhos que o ADR 0005 acrescentou
("Consequências") e por `reviews/1-01.md` N3; todos na trilha B, que já é em série; `frontend/src/design/**` (1-02, 1-07, 1-14, 1-17, 1-25, 1-28);
`frontend/src/App.tsx` e as rotas (toda F); `frontend/src/i18n/locales/pt-BR.json` (toda F);
`frontend/package.json` (1-07, 1-14, 1-17); `frontend/playwright.config.ts` (1-02, 1-29);
`compose.yaml` e `deploy/**` (só 1-04).

## ADR 0005 na onda

Aceito pelo Pedro em 30/11 com D1–D10 (`decisoes/2026-11-30.md §3`). Onde a story cita a spec num
ponto que um desvio muda, ela segue o ADR e cita o desvio.

| Desvio | O que muda na onda | Stories |
|---|---|---|
| D1, D2, D3 | Seguidores numa tabela só, `follower(entity_type, entity_id, user_id, followed_at)`, dona `access`, também para o negócio (sem `deal_follower`) | 1-11, 1-12, 1-22 |
| D4 | Colunas "enum" como `text` com `check` | 1-03 em diante (1-03, 1-06, 1-11, 1-12, 1-16, 1-19 citam) |
| D5 | `deletion_id` em `deal`, `activity`, `note`, `pipeline`; restaurar por operação | 1-16, 1-21, 1-26, 1-27 |
| D6 | `deals` → `activities` (porta "item com atividades" em `activities`) | 1-12, 1-16, 1-21, 1-26 |
| D7 | `/api/session` e `/logout` fora de `/api/v1/` (lista fechada no teste) | 1-03 |
| D8 | Coleções limitadas: lista simples; as que crescem: `{ items, next_cursor }` com `next_cursor` nulo até o limite | 1-06, 1-08, 1-13, 1-16, 1-20 |
| D9 | Dinheiro no `payload` do evento como número lido como `BigDecimal`; na API, string | 1-12, 1-21 |
| D10 | Etapa sem negócios é apagada de fato | 1-27 |

| Pergunta de produto do ADR | Hipótese seguida | Stories |
|---|---|---|
| 1. `_team` inclui subgrupos? | Não | 1-05 (critério 3) |
| 2. Usuário muda de grupo: os itens vão junto? | Sim (não acontece nesta onda) | 1-11 (critério 4, só a leitura da coluna); resposta antes do RF-USR-02 ou da 1-30 |
| 3. Restaurar negócio excluído com o funil | Restaura a operação inteira | 1-27 (critério 5), 1-28 (critério 2) |
| 4. Etapa só com negócios na lixeira conta como "com negócios"? | Sim | 1-27 (critérios 1 e 2), 1-28 (critério 6) |
| 5. Quem exclui uma nota | Autor, `deal.edit` no escopo, administrador | 1-26 (critério 6) |
| 6. Dono da atividade para `_own` | `owner_id` ou `assignee_id` | 1-16 (critério 8), 1-26 (critério 8) |

Resposta do Pedro que contrarie uma hipótese depois do QA da story vai para `conflitos/` dela
(`decisoes/2026-11-30.md §3`).

## Cobertura

### A. Requisitos dos módulos da onda

| Item da spec | Story | Ou: fora desta onda, porque |
|---|---|---|
| RF-IAM-01 | 1-08 (backend), 1-10 (tela) | — |
| RF-IAM-02 | 1-08 (criar no Keycloak, `execute-actions-email`, 72 h), 1-04 (segredo) | sincronia do grupo `/Perfis/*` ao convidar e ao mudar o papel: **1-30, bloqueada por P-19** |
| RF-IAM-03 | 1-03, 1-29 (e2e) | — |
| RF-IAM-04 | 1-09, 1-10 | assistente de transferência (RF-USR-08): onda seguinte (USR 🟡; transfere leads, contatos, projetos e WhatsApp, que não existem). Hipótese Q10 |
| RF-IAM-05 | 1-08, 1-10 | — |
| RF-USR-01 | 1-08 (lista na API), 1-10 (tela: lista, convidar, reenviar, desativar) | editar conjunto: **1-30 (P-19, C5, C7)**; editar grupo: com RF-USR-02; reativar: **1-33 (C12)**; último acesso: 1-03 grava `last_seen_at` |
| RF-USR-02 (grupos em árvore) | — | onda seguinte: não é pré-requisito do núcleo (os 6 cabem no grupo raiz, parte 1). A árvore é exercitada nos testes da 1-11 |
| RF-USR-03 (tela de conjuntos) | — | **bloqueada por C5** (catálogo final), **C7** e **P-19** (conjunto personalizado e perfil). Entra junto com a 1-30, na onda seguinte |
| RF-USR-04 | — | **1-31, bloqueada por C4 e C10** |
| RF-USR-05 | 1-12 (todo item nasce com o padrão da empresa, `OWNER_GROUP`) | o campo editável e o padrão configurável: **1-32, bloqueada por C2 e C5** |
| RF-USR-06 | 1-11 (tabela de seguidores e a regra no predicado), 1-12 (o dono segue o negócio) | adicionar e remover seguidores na tela e as notificações: onda seguinte (USR 🟡, NOT) |
| RF-USR-07 | 1-22 (troca de dono com `deal.changeOwner_*`) | notificação ao novo dono: NOT |
| RF-USR-08 | — | onda seguinte (ver RF-IAM-04) |
| RF-USR-09 (Should) | — | FLD |
| RF-PIP-01 | 1-06, 1-07 | — |
| RF-PIP-02 | 1-06, 1-07 | visibilidade do funil por grupo: **1-31 (C4, C10)** |
| RF-PIP-03, RF-PIP-04 | 1-27, 1-28 | — |
| RF-PIP-05 | 1-06 (configuração, mínimo 1), 1-13 (cálculo), 1-14 (card) | — |
| RF-PIP-06 | 1-16 (atividade concluída), 1-19 (mudança de etapa), 1-21 (nota criada) | arquivo, WhatsApp, proposta: TIM/WPP/PRP |
| RF-PIP-07, RF-PIP-08 | 1-06, 1-07 | — |
| RF-DEA-01 | 1-12, 1-15 | — |
| RF-DEA-02 | 1-12 (busca sem acento; criar pelo nome), 1-15 (selo NOVA) | aviso de duplicadas por CNPJ, e-mail ou telefone (RF-CON-06): CON |
| RF-DEA-03 | 1-12, 1-15 | campos personalizados no formulário: FLD |
| RF-DEA-04 | 1-15 | — |
| RF-DEA-05 | 1-17 | — |
| RF-DEA-06 | 1-19, 1-23 (barra e arrastar), 1-29 | campos obrigatórios personalizados: FLD (hipótese Q3); automações: AUT |
| RF-DEA-07, RF-DEA-08 | 1-19, 1-23 | — |
| RF-DEA-09 | 1-19, 1-23 (menu), 1-25 (zona Mover para) | — |
| RF-DEA-10 | 1-21, 1-25 | "Criar projeto" destacado: PRJ 🔴 (P-05) |
| RF-DEA-11 | 1-21, 1-25 | — |
| RF-DEA-12 | 1-20 (preferência), 1-25 | opção "Criar projeto": PRJ 🔴 (P-05) |
| RF-DEA-13 | 1-20 (configuração), 1-21, 1-24, 1-25 | — |
| RF-DEA-14 a RF-DEA-17 | 1-21, 1-25 (e 1-24 para RF-DEA-16) | — |
| RF-DEA-18 | 1-22, 1-23 | permissão por campo (RF-USR-09, Should): FLD |
| RF-DEA-19 | 1-23 (o Revisor confere em toda tela da onda) | — |
| RF-ACT-01, 02 | 1-13 (estado, função pura), 1-16 (denormalização na transação) | — |
| RF-ACT-03 a 06, 08 | 1-16 (sugestões), 1-18 | RF-ACT-04 pela lista e pelo calendário: com RF-ACT-14/15 (🟡) |
| RF-ACT-07 | 1-17 | — |
| RF-ACT-09 | 1-16 | — |
| RF-ACT-10 | 1-22, 1-23 | — |
| RF-ACT-11 | 1-16 | — |
| RF-ACT-12 (Should) | — | onda seguinte (recorrência) |
| RF-ACT-13 | 1-16, 1-18 | atualização pelas mudanças de **outros** usuários: tempo real (RF-UI-05), onda seguinte |
| RF-ACT-14, RF-ACT-15 | — | ACT 🟡 (lista e calendário), onda seguinte |
| RF-ACT-16 | 1-16, 1-17 | recorrência (RF-ACT-12) e campos personalizados (FLD); convidados: pós-v1 (§6.3) |
| RF-BRD-01 | 1-13 | — |
| RF-BRD-02 | 1-15, 1-18 (mudanças do próprio usuário) | mudanças de outros usuários: tempo real (RF-UI-05), onda seguinte |
| RF-BRD-03 | — | **pendência P-14** (lista final de ordenações) |
| RF-BRD-04 | 1-13, 1-14 | permissão "ver totais do funil": **C5** (se aceita, story nova) |
| RF-BRD-05 | 1-17 | — |
| RF-BRD-06, RF-BRD-07 | 1-13, 1-14 | — |
| RF-BRD-08 a RF-BRD-10 | — | BRD 🟡 (lista, previsão, arquivo) |
| RF-TRS-01 a RF-TRS-03 | 1-26, 1-28 | restaurar nota ou atividade sozinha: pela Lixeira (RF-TRS-06). Hipótese Q7 |
| RF-TRS-04 | 1-27, 1-28 | — |
| RF-TRS-05 | — | CON (não há página de pessoa nem de organização nesta onda) |
| RF-TRS-06 (Lixeira, purga) | — | TRS 🟡 (restauração), onda seguinte |
| RF-TRS-07 a RF-TRS-09 | — | TRS 🟡 (auditoria). 1-03 cria a tabela `security_log` e as stories gravam nela (RF-SEC-05); a consulta é RF-TRS-08 |
| RF-SEC-02 | 1-04 | — |
| RF-SEC-05 | 1-03 (login não convidado), 1-08 (convites), 1-09 (desativação), 1-16 (atividade excluída sozinha; acrescentado em 30/11, ADR 0005 item 1), 1-26, 1-27 (exclusões) | login e falhas pelo Keycloak (RF-TRS-09); mudança de permissão: 1-30 |
| RF-UI-07, 08, 09 | toda story F (Revisor confere); 1-02 (erro geral) | — |
| §8.5 menu: duplicar, mesclar, arquivar, ver alterações | — | duplicar: sem RF nem T (entra se o Pedro pedir); mesclar: sem RF de negócio; arquivar: RF-BRD-10 🟡; ver alterações: RF-TRS-07 🟡 |
| §8.5 compositor: Nota, WhatsApp, Arquivo, Proposta | — | só a aba Atividade nesta onda. Nota: módulo `timeline` (nesta onda a nota só nasce do comentário de perda, RF-DEA-17); os demais: WPP, TIM, PRP |
| §8.1 filtros, visões salvas, filtro rápido, personalizar cards | — | VIE 🟡; campos extras do card: P-14 |
| RF-UI-01 (adição rápida), T-044 | — | módulo UI, fora do escopo do passo 5 do roteiro |
| RF-UI-05 (tempo real) | — | onda seguinte. A primeira story com SSE herda a nota da Onda 0 ("SSE fecha quando a sessão some") |
| MFA para administradores (§5.1) | — | depende de `/Perfis/Administradores` sincronizado (1-30, P-19), da TI e de P-09 |

### B. Testes de paridade (Apêndice A)

| Teste | Story | Ou: fora desta onda, porque |
|---|---|---|
| T-001, T-002 | 1-13 (estado), 1-14 (indicador) | — |
| T-003, T-004, T-005 | 1-13 | — |
| T-006 | 1-15, 1-18 (mudança do próprio usuário) | a parte "mudanças de outros usuários": tempo real |
| T-007, T-008, T-009 | 1-13, 1-14 | — |
| T-010 | 1-17 | — |
| T-011 | 1-25 (Ganho, Perdido, Mover para), 1-28 (Excluir) | — |
| T-012 | 1-16, 1-18 | — |
| T-013, T-015, T-016, T-018 | 1-18 (e 1-16 para T-016) | — |
| T-014 | 1-18 (popover), 1-23 (Foco) | pela lista e pelo calendário: RF-ACT-14/15 |
| T-017 | 1-17 | — |
| T-019 | 1-16 | — |
| T-020, T-021 | 1-22, 1-23 | — |
| T-022, T-023 | 1-21, 1-25 | "Criar projeto": PRJ 🔴 |
| T-024 a T-029 | 1-20, 1-21, 1-24, 1-25 | — |
| T-030, T-031 | 1-19, 1-23 | — |
| T-032, T-033, T-034 | 1-26, 1-28 | — |
| T-035, T-043 | 1-27, 1-28 | — |
| T-036 | — | CON (RF-TRS-05) |
| T-037, T-038, T-039 | 1-12, 1-15 | T-039 sem campos personalizados (FLD) |
| T-040 | 1-15 | — |
| T-041, T-042 | 1-06, 1-07 | — |
| T-044 | — | módulo UI |
| T-045 | — | RF-ACT-14 (🟡) |
| T-046 | — | **1-32, bloqueada por C2 e C5** |

### C. Melhorias (Apêndice B)

| Item | Story | Ou: fora |
|---|---|---|
| B-001 | 1-21, 1-25 | — |
| B-002 | 1-16, 1-18 | — |
| B-003 | 1-26, 1-28 | — |
| B-004 | 1-21, 1-25 | — |
| B-005 | 1-21, 1-24, 1-25 | — |
| B-006 | 1-15, 1-18 | parte de tempo real (ver T-006) |
| B-007 | 1-06, 1-07 | — |
| B-008 | toda story F (Revisor) | — |
| B-009 | 1-27, 1-28 | — |
| B-010 | 1-23 | — |
| B-011 | 1-25 | — |
| B-012, B-013, B-014 (candidatas da sessão 5) | — | ainda não estão no Apêndice B. B-012: **1-34**; B-013: NOT; B-014: tempo real |

### D. Decisões da §7.10 (perguntas do estudo)

| Pergunta | Story | Ou: fora |
|---|---|---|
| Q-001 (primeiro clique) | toda story F (RF-UI-09) | — |
| Q-002 (restaurar atividades) | 1-26 (junto com o negócio) | sozinha: Lixeira (RF-TRS-06) |
| Q-003 | 1-20, 1-21 | — |
| Q-004 | 1-14 (o quadro abre o funil recém-criado) | — |
| Q-005 | 1-27, 1-28 | — |
| Q-006 | 1-11 | a parte de funil: 1-31 |
| Q-007 | 1-16, 1-18 | leads: LEA |
| Q-008 | ver RF-PIP-06 | — |
| Q-009 (tempo real) | — | onda seguinte |
| Q-018 | 1-21 | — |

### E. Catálogo de eventos (§10.1), linhas que a onda toca

| Evento | Story | Ou: fora |
|---|---|---|
| `user.activated` | 1-03 | — |
| `user.invited` | 1-08 | — |
| `user.deactivated` | 1-09 | — |
| `deal.created` | 1-12 (com o teste de `BigDecimal`, `reviews/0-12.md` N8) | — |
| `deal.updated`, `deal.owner_changed` | 1-22 | — |
| `deal.stage_changed`, `deal.pipeline_changed` | 1-19 | — |
| `deal.won`, `deal.lost`, `deal.reopened` | 1-21 | — |
| `deal.next_step_missing` | 1-16 | — |
| `deal.deleted`, `deal.restored` | 1-26 | — |
| `deal.rotten` | — | exige uma tarefa periódica que ninguém consome ainda. *Depois, se:* o primeiro consumidor (AUT, NOT ou webhook) |
| `deal.archived` | — | RF-BRD-10 🟡 |
| `activity.created`, `activity.updated`, `activity.completed` | 1-16 | — |
| `activity.deleted` | 1-16, 1-26 | — |
| `activity.due` | — | exige tarefa periódica; primeiro consumidor é o lembrete (NOT) |
| `note.created` | 1-21 | — |
| `note.deleted` | 1-26 | — |
| `person.created`, `organization.created` | 1-12 | demais eventos de pessoa e organização: CON |

Nenhum consumidor de negócio nasce nesta onda: os eventos ficam na `outbox_event` e são repassados
pelo `worker` sem ouvinte (ADR 0002). Cada story confere o envelope que grava.

### F. Notas herdadas da Onda 0 (`planning/FILA.md`, 25/11)

| Nota | Story |
|---|---|
| `platform.events` com `@NamedInterface` na primeira story que o usar (`decisoes §31.6`) | **1-03** (publica `user.activated`), com o gêmeo "`platform.openapi` continua fechado" |
| `platform.mail` com `@NamedInterface` na primeira story que o usar | **nenhuma story desta onda manda e-mail de negócio**: o convite e a redefinição de senha saem pelo próprio Keycloak (`execute-actions-email`, RF-IAM-02). A nota passa para a onda seguinte (NOT) |
| Teste de `BigDecimal` para dinheiro no payload do evento (`reviews/0-12.md` N8) | **1-12** (`deal.created` com valor), repetido em 1-21 (ganho e perda levam o valor) |
| Tela de erro geral e sessão relida (`decisoes §30.4`; `reviews/0-19.md` N6, N7) | **1-02**; o 401 em `ISO-8859-1` (`decisoes §31.5`) é do backend: **1-03** |
| Suíte do backend com `caffeinate -i`, nunca duas juntas | "Tabela de colisão" (a suíte é recurso exclusivo) e o "Como verificar" de toda story B |
| Gatilho "primeira story que tocar `platform.events`": `correlation_id` com `randomUUID`, `WorkerEventStaleness` relendo `crm.mode` (`atalhos.md`) | **1-01** decidiu: **não muda** (ADR 0005 item 8, gatilhos novos em `atalhos.md`); a 1-03, critério 11, não toca nenhum dos dois |
| Gatilho "portão da Onda 1": `ObjectStorage` com uma implementação só (`decisoes §31.4`) | Portão desta onda |

## As decisões da parte 3 da sessão 5 e o que cada uma toca

Fonte: `planning/decisoes/2026-11-26-roteiro-sessao-5.md`, parte 3. As recomendações do roteiro são
**hipóteses**; esta onda não as implementa. "Bloqueia" quer dizer que a story não é despachada antes
da decisão. "Sensível" quer dizer que a onda segue a spec de hoje e, se a decisão mudar a spec, entra
uma story nova (ou um `conflitos/`, se a story já tiver congelado).

| Decisão | Bloqueia | Sensível (a onda segue a spec de hoje) |
|---|---|---|
| **C1** seguir um usuário | — | — (a spec não tem; nada na onda depende) |
| **C2** padrão de "Visível para" | **1-32** (o padrão configurável) | 1-12: todo item nasce com o padrão da empresa, `OWNER_GROUP` (§5.4, R-039) |
| **C3** nota ou atividade ligada a vários itens | — | 1-16 e 1-22: a atividade ligada a um negócio segue a visibilidade do negócio; sem negócio, a da pessoa ou organização; sem vínculo, dono, responsável e administradores (§5.4). Se C3 for "ver todos os ligados", o predicado de atividade endurece numa story nova |
| **C4** dono num funil bloqueado | **1-31** | 1-22 (troca de dono): sem visibilidade de funil nesta onda, a situação não acontece |
| **C5** quatro permissões ausentes da §5.5 | **1-30**, **1-32**, RF-USR-03 | 1-05: o catálogo é o da §5.5 de hoje e aceita chave nova sem migração de dados; 1-13/1-14: os totais aparecem para todos |
| **C6** um admin ou dois | — | 1-03, 1-05: um `is_admin` só, como a §6.3. Ver Q6 |
| **C7** conjunto padrão do usuário comum | **1-30**, RF-USR-03 | — |
| **C8** item ligado oculto | — | 1-22, 1-23: provisório, a página do negócio mostra que existe um vínculo restrito **sem revelar nome nem dado** e sem "Pedir acesso"; o texto e a ação finais são da decisão |
| **C9** notificação de item invisível | — | — (NOT) |
| **C10** funil sem acesso | **1-31** | — |
| **C11** ação sem permissão | **1-34** | toda F: nesta onda o controle aparece e o backend recusa com a mensagem de RF-UI-08 (1-05, 1-02) |
| **C12** reativar | **1-33** | 1-09: desativar não apaga nada que a reativação precise |
| **B-012** | **1-34** (a tela se atualiza quando o conjunto muda) | a mensagem "falta permissão" já é RF-UI-08: 1-02 e 1-05 |
| **B-013** | — | — (NOT, menções) |
| **B-014** | — | — (tempo real) |
| **P-19** os 4 perfis | **1-30** | 1-03 e 1-08: o convite e o primeiro login não tocam em `/Perfis/*`; `roles` e `groups` continuam sem autorizar nada |

## Perguntas para o Pedro (pelo Orquestrador)

Dúvidas da spec que esta onda não decide. Cada uma tem a hipótese com que a story segue se não houver
resposta antes do QA dela; a resposta que contrariar a hipótese depois disso vai para `conflitos/`.

**Estado em 2026-11-30:** Q1–Q10 e Q13 **aceitas** como estão (`decisoes/2026-11-30.md §1`); Q11
**respondida** (ADR 0005 aceito com D1–D10, §3); só **Q12** continua aberta. As 6 perguntas de produto
do ADR 0005 seguem a hipótese dele (seção "ADR 0005 na onda").

| # | Pergunta | Hipótese da onda | Story | Trava o QA? · Estado em 30/11 |
|---|---|---|---|---|
| Q1 | Quem é o **primeiro administrador**, se todo usuário entra por convite de um administrador (D-08)? A spec não diz | Um e-mail por configuração (`CRM_BOOTSTRAP_ADMIN_EMAIL`): na primeira subida sem nenhum administrador, o CRM cria a empresa, o grupo raiz, o conjunto Administrador e esse usuário como `INVITED` com `is_admin`; o primeiro login o vincula. Sem a variável, nada é criado | 1-03, 1-04 | não · **aceita** (§1) |
| Q2 | O negócio exige pessoa ou organização (RF-DEA-01), mas CON é 🟡 e não está nesta onda. Pode haver pessoa e organização **mínimas** (só nome, dono e visibilidade), criadas pelo formulário do negócio (RF-DEA-02), sem página, lista nem deduplicação? | Sim | 1-12, 1-15 | não · **aceita** (§1) |
| Q3 | Os campos obrigatórios por etapa (RF-DEA-06) podem ser, nesta onda, só os campos padrão do negócio (valor, data prevista, probabilidade, pessoa, organização), ficando os personalizados para o FLD? | Sim | 1-06, 1-19, 1-23 | não · **aceita** (§1) |
| Q4 | A nota da atividade e o comentário da perda podem ser **texto simples** nesta onda (a §6.3 diz "HTML sanitizado")? | Sim: texto simples, exibido escapado. *Depois, se* entrar um editor rico: o sanitizador | 1-16, 1-21 | não · **aceita** (§1) |
| Q5 | Qual o nome do grupo de visibilidade raiz em que entram todos até existir a tela de grupos (RF-USR-02)? | "Akeel" (trocável depois) | 1-03 | não · **aceita** (§1) |
| Q6 | `app_user.is_admin` e o conjunto Administrador são a mesma coisa? (a §6.3 tem os dois; liga com C6) | `is_admin` é verdadeiro **se e só se** o conjunto do usuário é o Administrador padrão; o CRM o mantém, ninguém o edita à parte | 1-03, 1-05, 1-08 | não · **aceita** (§1) |
| Q7 | Nesta onda o negócio excluído se restaura pela página dele (RF-TRS-01), mas a Lixeira (RF-TRS-06) e a purga ficam para a onda seguinte: nota e atividade excluídas sozinhas ficam guardadas sem tela de restauração até lá. Pode? | Sim | 1-26 | não · **aceita** (§1) |
| Q8 | "Criar projeto" no ganho (RF-DEA-10, RF-DEA-12) some até o PRJ (🔴 P-05). Ciência | — | 1-25 | não · **aceita** (§1) |
| Q9 | O tempo real (RF-UI-05: mudanças de outros usuários no quadro, na página e no contador) fica para a onda seguinte. Ciência | — | 1-14, 1-18 | não · **aceita** (§1) |
| Q10 | Desativar sem o assistente de transferência (RF-USR-08): os negócios abertos do desativado ficam com ele até o assistente existir (onda seguinte). Pode? | Sim (não há produção) | 1-09 | não · **aceita** (§1) |
| Q13 | Quem edita as configurações da empresa (motivo livre, acompanhamento pós-ganho)? A §5.5 não tem chave para isso | O administrador (`is_admin`) | 1-20, 1-24 | não · **aceita** (§1) |
| Q11 | **ADR 0005** (1-01) precisa do seu aceite, como os ADRs 0002 e 0003 | — | 1-01 | ~~sim, o da 1-03~~ · **respondida em 30/11**: "Aceito o ADR", com D1–D10 e as 6 hipóteses (§3). Destrava o QA da 1-03 |
| Q12 | A **parte 3 da sessão 5** (C1–C12, B-012–B-014, P-19) | — | 1-30 a 1-34 | **sim, o delas** |

## Pendências que esta onda não resolve

| Identificador | O que bloqueia | Quem decide |
|---|---|---|
| Parte 3 da sessão 5: C2, C4, C5, C7, C10, C11, C12, B-012, P-19 (ver a tabela acima) | 1-30 a 1-34; RF-USR-03 | Pedro |
| P-14 (ordenações do quadro e campos extras do card) | RF-BRD-03 e "personalizar cards" (§8.1) | PO |
| P-05 (projetos) | "Criar projeto" no ganho | Akeel (entrega) |
| P-18, resto: *Valid post logout redirect URIs* do `crm-bff` com `https://crm.akeel.com.br/` | nada local; o logout contra o Keycloak real | Akeel (TI) |
| Segredo real da conta de serviço `crm-api` (canal seguro) | convite e desativação contra o realm real (1-08, 1-09). Localmente, o realm de teste basta | Akeel (TI) → Pedro |
| SMTP do realm `crm` igual ao do relay (§10.4: "a confirmar com a TI") | o e-mail de convite real. Localmente, o Keycloak de teste manda para o Mailpit | Akeel (TI) |
| P-09 (MFA) | MFA obrigatório para administradores | Akeel (Workspace) |
| Acesso à VPS e liberação do deploy (`decisoes §24`, `§29`) | homologação e produção reais; a onda prova tudo na homologação local | Pedro |

## Portão

Rodar na raiz, nesta ordem, com data e máquina, **cada suíte do backend com `caffeinate -i` e
sozinha**:

- `comandos.pre_requisito` → exit 0.
- `caffeinate -i sh -c '<comandos.suite>'` → verde: back e front com a contagem medida no portão,
  **0 falhas, 0 pulados**; `cmp` do contrato com exit 0; `verificar-portabilidade.sh` com exit 0.
- `comandos.arquitetura` → verde, com os módulos novos listados na linha
  `[ModularityTest] módulos detectados`, e a lista igual à de `docs/arquitetura/modulos.md`.
- `docker compose up -d --wait && (cd frontend && npx playwright test)` → verde (0-20 e os fluxos da
  1-29).
- `sh deploy/deploy.sh homologacao-local` → exit 0 (inclui o e2e contra as imagens e os cabeçalhos da
  1-04).
- Sem achado bloqueante aberto em `reviews/`.
- **Revisão ampla** das stories de IAM, USR e TRS (1-03, 1-04, 1-05, 1-08 a 1-11, 1-26 a 1-28), porque
  as três áreas estão em `rigor_completo_em`.
- Gatilho do portão (`decisoes §31.4`): `ObjectStorage` com uma implementação só; se nada novo a usa
  como interface, vira classe (Arquiteto decide).
- Cobertura: todo item acima com story fechada ou "fora desta onda" com motivo; 1-30 a 1-34 ou
  despachadas (se a parte 3 chegou) ou levadas para a onda seguinte com o bloqueio.

## Fechamento

<escrito pelo Orquestrador no /portao: medições com data e máquina, dívida do Ponytail, o que ficou
para depois>
