# 1-03 — sabotagens

Gravado pelo Orquestrador a partir dos relatórios dos papéis (o caminho é do Orquestrador; `time.yml`).

## Arquiteto — critérios 9 e 12 (backend `8cdc538`, 2026-11-30, macOS, JDK 25)

Procedência: ⚠️ relato do Arquiteto; os logs completos estão em `onda-1/1-03-arquiteto-logs/`. Clone de
diretório único `scratchpad/arq-1-03-20261130122107`, base **S0** = `8cdc538` + `platform/events/package-info.java`
(25/25, exit 0). Depois de cada sabotagem, `reset --hard` + `clean`.

Medição no `backend/` real (`comandos.arquitetura`): 25 testes, 1 falha esperada
(`platform_exposes_events_to_domain_modules_and_keeps_its_other_packages_closed`, que espera o `package-info.java` do Dev).

| # | Regra | Sabotagem | Resultado |
|---|---|---|---|
| S1 | crit. 9 (controle) | `deals` usa `DomainEvents`/`DomainEvent` | exit 0, 25/0 |
| S2 | crit. 9 (gêmeo `platform.openapi`) | `deals` usa um tipo público de `platform.openapi` | exit 1: `verify()` e a tabela de dependências |
| S3 | crit. 9 | `@NamedInterface("openapi")` | exit 1: interface extra `openapi` |
| S4 | item 1 (tabela) | `pipelines` com campo `deals.Deal` | exit 1: `pipelines -> deals`; `verify()` verde (sem ciclo), só a tabela pega |
| S5 | item 1 | módulo `leads` sem linha | exit 1: `module leads has no row` |
| S6 | item 1 | `identity` usa `platform.RunModes` (pacote base) | exit 1: fora das interfaces nomeadas |
| S7 | item 2 (posse) | `activities` com `update deal set …` | exit 1: `deal is named by [activities, deals]` |
| S7b | item 2 | `activities` com `DSL.table(DSL.name("deal"))` | exit 1: idem |
| S7c | item 2 (controle) | só `deals` nomeia `deal` | exit 0 |
| S8 | item 3 (rotas) | `@GetMapping("/api/deals")`, contrato regenerado | exit 1: `["/api/deals"]` |
| S9 | item 3 | `/logout` fora da lista fechada | exit 1: `["/logout"]` |
| S10 | item 3 (dinheiro) | `deals.SabMoney { double value; }` | exit 1: campo `double` |
| S10b | item 3 | `Optional<Double>`, `List<Float>`, `float[]` | exit 1: parâmetros e retornos |
| S11 | item 7 (relógio) | `LocalDate.now(clock)` em `deals` | exit 1 |
| S12 | item 7 | `Instant.now()`, `LocalDate.now(ZoneId)`, `currentTimeMillis`, `new Date()`, `Clock.systemUTC()` | exit 1: duas regras |
| S12c | item 7 (controle) | `now(clock)` em `platform`; `LocalDate.ofInstant(Instant.now(clock), zone)` em `deals` | exit 0 |

**Mais estrito que o ADR** (para o Revisor): relógio também proíbe `now(ZoneId)`, `new Date()`,
`Calendar.getInstance`, `Clock.tick*`, `InstantSource.system`; ponto flutuante pega genérico e array; posse
pega `truncate` e schema; `identity`, `access` e `audit` não usam o pacote base de `platform`.

**Limites:** a regra de rotas depende do `OpenApiContractTest` (na suíte) manter o `openapi.json`; a posse é
varredura de texto (SQL concatenado escapa). O item 6 do ADR fica com 1-26 e 1-27 ("Guardado por"), não aqui.
