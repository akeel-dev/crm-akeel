# Medição de mutação (PIT e Stryker) — Arquiteto, 2026-11-30

Despacho do Orquestrador para a Emenda 1, item 3 (`TIME.md`). Clones descartáveis; raiz, `backend/` e
`frontend/` intocados. Logs nesta pasta (`pit-run1..6.log`, `stryker-run1..5.log`, `baseline.log`).
ADR proposto, **não aceito**: `0006-mutacao-por-ferramenta.md` (o modo selvagem congela `docs/adr/`,
`planning/emergencia/REGRAS.md` §6 trava 6; entra só se o Pedro liberar).

## Números (✅ execução, Apple M1 8 GB, JDK 25.0.5.1, PIT 1.30.2, Stryker 10.1.1)

PIT nas 4 classes da 1-03 (`CrmUsers`, `SessionController`, `SecurityConfig`, `FirstAdministrator`), 40 mutantes:

| # | Testes candidatos | Timeout | Tempo | Mortos | Timeout | Erro | Sobrev. | Sem cob. |
|---|---|---|---|---|---|---|---|---|
| 1 | 9 classes do QA | padrão | 31,9 min | 27 | 6 | 0 | 3 | 4 |
| 2 | `identity.*Test` | padrão | 39,2 min | 13 | 15 | 7 | 1 | 4 |
| 3 | 9 classes do QA | 180 s | 10,0 min | 31 | 0 | 0 | 5 | 4 |
| 4 | `identity.*Test` | 180 s | 11,8 min | 34 | 0 | 0 | 2 | 4 |
| 5 | suíte inteira | 180 s | 26,3 min | 35 | 0 | 0 | 1 | 4 |
| 6 | `identity.*Test` + N1, só `SessionController` | 180 s | 160 s | 4 | 0 | 0 | 1 | 0 |

- Sem `timeoutConstant=180000` o placar é falso (Testcontainers sobe a cada minion; TIMED_OUT conta como morto).
- A sabotagem SJ da 1-03 aparece como NO_COVERAGE; o teste do N1 mata 3 de 4 (sobra `clearContext()`, provável equivalente, não verificado).
- `withHistory` exige Arcmutate (pago); sem incremental no PIT aberto.

Stryker em `frontend/src/api/client.ts` (77 mutantes): completa 91 s (83,12%); `--incremental` 16–20 s.
Sobreviventes estáveis: `problemDetail` (corpo não JSON, sem `detail`, `detail` em branco) e o cancelamento de `onApiFailure`.

## Recomendação do Arquiteto

Por story, só nas classes/arquivos alterados, candidatos = testes do módulo; Stryker com `--incremental`.
Revisor lê SURVIVED e NO_COVERAGE como sobrevivente; TIMED_OUT/RUN_ERROR/Timeout inconclusivo; sem limiar.
No modo selvagem, só zona A. Proposta de `comandos.mutacao_backend`/`mutacao_frontend` no ADR (o `time.yml` é do Pedro).
Pendências se aceito: Dev (`backend/pom.xml`, `frontend/package.json`), DevOps (`frontend/.gitignore`: `reports/`, `.stryker-tmp/`).

## Achados novos (nota, fora do recorte)

`FirstAdministrator:25` (`< 1` → `<= 1` sobrevive); `client.ts` `problemDetail` e cancelamento de `onApiFailure`.
