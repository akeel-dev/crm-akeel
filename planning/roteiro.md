# Roteiro até o objetivo — crm-akeel

Dono: Orquestrador. O mapa do que falta, na ordem, com o dono de cada passo. É
apresentado ao humano em toda sessão fria, resumido.

**Objetivo:** a Akeel larga o Pipedrive. Os módulos **Must** da spec (§3.1)
funcionando em produção, e a migração ensaiada duas vezes antes da virada (spec
§3.2). O prazo depende da P-07.

| # | Passo | Dono | Depende de | Estado |
|---|---|---|---|---|
| 1 | Plugins instalados e `.claude/settings.json` gravado | humano | — | feito em 24/11 |
| 2 | ADR 0001: a stack, os comandos e os caminhos | arquiteto | 1 | aceito em 24/11 |
| 3 | `time.yml` com `comandos`, `escrita.qa` e `escrita.dev` | humano | 2 | feito em 24/11 (Orquestrador, autorizado) |
| 4 | Onda 0: fundação (spec §4: CI/CD, Keycloak, outbox e jobs, design system, backups, e-mail do sistema), teste de arquitetura e diagrama de módulos | planejador → time | 3 | **fechada em 25/11** (portão; ver `planning/ondas/onda-0.md`) |
| 5 | Ondas do núcleo de vendas, em ordem de dependência: IAM → USR, PIP → DEA → ACT, BRD, TRS (os ✅ primeiro) | time | 4 | pendente |
| 6 | Sessões de estudo do Pipedrive (spec §14.2), em paralelo desde já, para destravar os módulos 🟡 | humano (método RES) | — | pendente |
| 7 | Pendências da Akeel (spec §14.1, P-01 a P-19); as 🔴 travam MIG, PRP, RPT, AUT, WPP e PRJ | humano com a Akeel | — | pendente |
| 8 | Módulos 🟡 e 🔴 conforme as pendências fecham | time | 6, 7 | pendente |
| 9 | Migração: dois ensaios completos (RF-MIG-04) | time + humano | 8, P-06 | pendente |
| 10 | Virada para produção | humano | 9, P-07 | pendente |

## Estimativa de entrega (Orquestrador, 2026-11-30) — ⚠️ hipótese, refazer no portão da Onda 1

**Base medida:** Onda 0 = 20 stories de fundação em 24–25/11. Onda 1 = 1 dia de execução (30/11):
1-01 e 1-02 fechadas, 1-03 em reconferência; 2 de 3 precisaram de segunda revisão. Histórico: 6 de 23
revisões não passam de primeira. Ritmo de negócio adotado: **2,5 a 4 stories por dia útil**, 2 em paralelo.

**Escopo:** a spec tem 229 RFs (219 Must). A Onda 1 toca 83 (34 stories, ~2,4 RF por story). Restam
~136 RFs Must → **60 a 75 stories** além da Onda 1.

| Etapa | Stories | Dias úteis | Fim estimado | Condição |
|---|---|---|---|---|
| Onda 1 (29 restantes, 17 rodadas) | 29 | 9–12 | 11/12 a 16/12/2026 | — (1-30..1-34 esperam a parte 3 da sessão 5) |
| Restante dos módulos Must (USR, CON, FLD, VIE, IMP, LEA, PRD, NOT, API, UI, LGPD, resto de BRD/ACT/TRS) | 60–75 | 20–30 | fim de jan. a meados de fev./2027 | sessões de estudo dos 🟡 em dia; recesso de fim de ano descontado |
| Módulos 🔴 (MIG, PRP, RPT, AUT, WPP) | dentro do acima | — | idem | **P-01 a P-06 respondidas pela Akeel até meados de dez.** |
| Deploy na VPS + 2 ensaios de migração + virada | — | 10–15 | **meados de fev. a meados de mar./2027** | P-06 (dados), P-07 (prazo), VPS liberada |

**Faixa:** melhor caso meados de fevereiro de 2027; **provável março de 2027**; abril ou depois se as
pendências 🔴 da Akeel passarem de dezembro. O gargalo provável não é o ritmo do time, é P-01–P-07 e as
sessões de estudo.
