# Dívida — crm-akeel

Dono: Orquestrador. Registro central das dívidas técnicas, de processo e de produto. Cada dívida
continua também onde nasceu (revisão, `planning/FILA.md`, `COLHEITA.md`); aqui ela ganha contexto,
dono e destino num só lugar. Ao quitar, mude o Estado para `paga` e cite o commit; ao adiar, cite a
decisão escrita do Pedro. **Substituir, não apagar.**

- **Id:** o código da origem (`1-03/N1` = achado N1 de `reviews/1-03.md`; `P` = processo).
- **Gravidade:** como a revisão classificou (bloqueante, média, baixa).
- **Destino:** a story ou a onda que paga, ou "decisão do Pedro".

## Resumo

Atualizado: 2026-11-30.

| Id | Dívida | Gravidade | Dono | Destino | Estado |
|---|---|---|---|---|---|
| 1-03/B1 | Sabotagens dos critérios 2 a 8 sem registro (critério 10) | bloqueante | QA | correção da própria 1-03 | **paga** (`ea1c0ec`; reconferida pelo Revisor em 30/11) |
| 1-03/N1 | Ramo 401 da sessão sem `app_user` ativo sem teste (sabotagem SJ sobreviveu, confirmada pelo Revisor e pelo QA) | média | QA | correção da 1-03 (decisões 30/11 §4) | **paga** (backend `ab774c0`) |
| 1-03/N5 | `SISTEMA.md` e `docs/arquitetura/modulos.md` desatualizados | média | Arquiteto | próximo despacho do Arquiteto | aberta |
| P1 | e2e medido por um só caminho no portão | média | Orquestrador | `/colher` e portão da Onda 1 | aberta |
| P2 | Commits só locais, sem push | média | Pedro | permissão de escrita na `akeel-dev` | aberta |
| 1-03/N2 | Recusa por domínio ou e-mail não verificado não vai ao `security_log` | baixa | Pedro (decisão) | story futura (abaixo) | aberta |
| 1-03/N3 | Troca de e-mail no Keycloak vira erro de banco | baixa | Dev | story futura (abaixo) | aberta |
| 1-03/N4 | 401 fora do RFC 9457; campos de `SessionView` sem `required` | baixa | Dev | 1-05 | aberta |
| 1-03/N6 | Escrita morta em `CrmUsers.admit` (ramo `ACTIVE`) | baixa | Dev | próxima story que tocar `CrmUsers` | aberta |
| 1-03/N7 | Registro da story vazio | baixa | Planejador | fechamento da 1-03 | **paga** (Registro preenchido em 30/11) |
| 1-02/N2 | Indicador de carregamento de rota sem teste | baixa | QA | primeira story com `loader` | aberta |
| 1-02/N3 | Escrita que falha por rede não avisa ninguém | baixa | Dev | critério da primeira tela que grava | aberta |
| 1-02/N4 | Barramento próprio de ouvintes no cliente da API | baixa | — | desvio consciente; só registro | aberta |
| 1-02/N5 | `CRM_STORAGE_*` fixos no `playwright.config.ts` | baixa | Dev | próxima mudança no e2e | aberta |
| P3 | ⛳ e `ESTADO.md` atrasados em relação aos commits | baixa | Orquestrador | portão da Onda 1 | aberta |
| P4 | Seção Registro das stories fica vazia (1-02 e 1-03) | baixa | Planejador | regra no fechamento de cada story | aberta |

Testes intermitentes conhecidos (`reviews/0-11.md` N6, `reviews/0-20.md` N1) **não** entram como dívida
a pagar: decisão do Pedro de 30/11, para não atrasar a entrega.

## Story 1-03: só entra quem foi convidado

A revisão de 30/11 (`reviews/1-03.md`, `54ab8dc`) mediu o código e os testes como bons: backend 220/220,
frontend 279/279, arquitetura 25/0. Não passou só pelo B1.

- **B1 — sabotagens dos critérios 2 a 8 sem registro.** O vermelho do QA falhava por falta da tabela
  `app_user`: provava que o teste roda, não que pega a regra. O QA refez o ritual (32 sabotagens
  vermelhas, gêmeos dos critérios 4, 5 e 6), gravado em `planning/arquivo/1-03-sabotagens.md` (`ea1c0ec`).
- **N1 — ramo 401 sem teste.** `SessionController.session`: quem tem sessão aberta mas não tem
  `app_user` ativo deveria ter a sessão invalidada e receber 401. Trocar o ramo por uma sessão montada
  do token deixa os 40 testes verdes. No deploy da 1-03, todo mundo com sessão antiga (30 dias) passa
  por esse ramo. O ADR 0005, item 3, exige o 401.
- **N2 — recusa por domínio não vai ao log.** E-mail fora de `@akeel.com.br` ou não verificado vai para
  `/acesso-recusado` sem linha em `security_log`. O RF-IAM-03 e o RF-SEC-05 pedem registrar falhas de login.
- **N3 — troca de e-mail no Keycloak.** Conta já vinculada que troca o e-mail para o de outro convidado
  estoura o `unique` de `keycloak_sub`: erro genérico, sem `/acesso-recusado` e sem log. Não medido.
- **N4 — formato do 401.** Sai `{code, detail}`; o ADR 0005 pede `application/problem+json`. O tratador
  central nasce na 1-05.
- **N5 — documentação do Arquiteto.** `SISTEMA.md` mostra 2 módulos e `BUILD FAILURE`; o medido é 4
  módulos e `BUILD SUCCESS`. `modulos.md` marca `access` e `audit` como futuros.
- **N6 — escrita morta.** `CrmUsers.admit` regrava `keycloak_sub` com o mesmo valor no ramo `ACTIVE`.
- **N7 — Registro vazio** na story, embora os commits existam.

## Story 1-02: casca do frontend e erros da API

Fechada em 30/11 após reconferência (`reviews/1-02.md`, `f9e6038`).

- **N2 —** a parte "rota" do indicador de carregamento (`src/App.tsx`) não é exercitada: nenhuma rota tem `loader`.
- **N3 —** em `src/api/client.ts`, `fetch` que lança (rede) não avisa; escrita com 401 e releitura 200
  some em silêncio. Fere o RF-UI-08.
- **N4 —** barramento de ouvintes próprio no middleware, no lugar do `onError` do TanStack Query.
  Justificável (pega chamadas fora do Query).
- **N5 —** `CRM_STORAGE_ENDPOINT` e `CRM_STORAGE_BUCKET` literais no `playwright.config.ts`, sem sobrescrita
  pelo ambiente.

## Dívida de processo

- **P1 —** o `npm run e2e` ficou quebrado de 25/11 a 30/11 (`5e501d7`) e o portão da Onda 0 não viu,
  porque mediu o e2e só pela homologação. Resolvido na 1-02. O portão passa a medir pelos dois caminhos.
- **P2 —** 21 commits no raiz, 4 no backend e 9 no frontend sem push desde 26/11 (falta Write na `akeel-dev`).
- **P3 —** na retomada de 30/11, a ⛳ dizia 1-03 com o Arquiteto, com QA, Dev e suíte verde já
  commitados. `ESTADO.md` é de 25/11.
- **P4 —** a seção Registro fica vazia (1-02, 1-03). Proposta: story só fecha com o Registro preenchido.

## Story futura recomendada: toda recusa de login vai ao log de segurança

Junta 1-03/N2 e 1-03/N3, módulo IAM (rigor completo). Depende do aceite do N2 pelo Pedro e da 1-03
fechada; a onda fica com o Planejador.

**Objetivo.** Toda tentativa de login recusada termina em `/acesso-recusado` e grava uma linha em
`security_log`, com o motivo (RF-IAM-03, RF-SEC-05).

**Critérios de aceite (rascunho):**
1. E-mail fora de `@akeel.com.br` → `/acesso-recusado` e `security_log` com motivo "domínio".
2. E-mail não verificado → o mesmo, motivo "e-mail não verificado".
3. Conta do Keycloak cujo e-mail passou a ser o de outro convidado, com `keycloak_sub` já vinculado →
   o mesmo, motivo próprio, sem erro de banco.
4. A recusa "não foi convidado" da 1-03 continua igual.

**Pergunta aberta (LGPD):** o log guarda o e-mail completo de quem tentou entrar, só o domínio, ou só o motivo?

**Outras candidatas:**
- **1-03/N1** antes do deploy da 1-03, como correção curta do QA (só teste).
- **1-02/N3** como critério de aceite da primeira tela que grava.

## Tomada no modo selvagem (desde 2026-11-30)

Cada linha é algo que o modo pulou ou adiou (`planning/emergencia/REGRAS.md`). Na volta
(`planning/emergencia/PLAYBOOK-DE-VOLTA.md` passo 5), cada uma é paga pelo método normal ou adiada por
decisão escrita do Pedro.

| Id | Data | O que ficou para trás | Onde | Dono na volta | Como se paga | Estado |
|---|---|---|---|---|---|---|
| S-01 | 30/11 | Modo ligado sem push. **Raiz publicado em 30/11** (`d099cbf` + tag). Backend e frontend seguem só neste Mac: a conta `PedrodeAndradecf` não vê `crm-akeel-backend` nem `crm-akeel-frontend` | `akeel-dev` | Pedro | Write nos dois repositórios de produto (ou repositórios privados próprios, com transferência depois). Enquanto isso, o Orquestrador gera `git bundle --all` verificado dos dois no fecho de cada dia em `~/crm-akeel-bundles/` (mesmo disco: protege contra erro de git, não contra perda do Mac). Decisão do Pedro em 30/11: seguir assim por enquanto | parcial |

