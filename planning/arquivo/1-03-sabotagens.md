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

## QA — critérios 2 a 8 (backend `166f19e`, 2026-11-30, macOS, JDK 25) — correção do B1 de `reviews/1-03.md`

Procedência: ⚠️ relato do QA; logs e diffs de cada sabotagem, e o script que as rodou, em
`onda-1/1-03-qa-logs/` (`<ID>.log`, `<ID>.diff`, `run.sh`). Clone descartável com HEAD `166f19e`.
Cada sabotagem: diff gravado → `comandos.teste_unico` nas classes-alvo → `git checkout . && git clean -fd src openapi`
→ `git status --short` vazio (vazio em todas).

Linha de base, 9 classes (`FirstAdministratorTest`, `FirstLoginLinkTest`, `AccessRefusedTest`, `SessionViewTest`,
`UnauthorizedEncodingTest`, `NoRoleAuthorizationTest`, `SessionContractTest`, `SessionAcrossInstancesTest`,
`BffLoginTest`): **S0** antes e **S1** depois de tudo, ambas `Tests run: 40, Failures: 0, Errors: 0`, exit 0.

| # | Crit. | Teste | Sabotagem (linha do `166f19e`) | Resultado |
|---|---|---|---|---|
| F1a | 2 | `FirstAdministratorTest#theFirstStart…` | `AccessSetup.java:89` → `SET_IS_DEFAULT, false` | vermelho (`:54`) |
| F1b | 2 | idem | `PermissionCatalog.java:12` → sem `privacy.manage` | vermelho (`:55`) |
| F2 | 2 | `#withAnAdministratorAlreadyInTheDatabase…` | `CrmUsers.java:70` → `if (false)` | vermelho (`:96`) |
| F2 | 2 | `#startingAgainCreatesNothingNew` | idem | vermelho por erro `DuplicateKey` (o `unique` de `email` segura); ver F2b |
| F2b | 2 | `#startingAgainCreatesNothingNew` | `CrmUsers.java:69` → recria company, grupo e conjunto a cada subida | vermelho (`:80`) |
| F3a | 2 | `#withoutTheVariable…` | `FirstAdministrator.java:22` → `if (false)` | vermelho por erro: a aplicação não sobe, que é o afirmado |
| F3b | 2 | idem | `FirstAdministrator.java:23` → semeia `padrao@akeel.com.br` sem a variável | vermelho (`:110`) |
| F4 | 2 | `#anEmailOutsideTheAkeelDomain…` | `FirstAdministrator.java:25` → sem `endsWith(@akeel.com.br)` | vermelho (`:124`) |
| F4b | 2 | idem | `FirstAdministrator.java:26-27` → mensagem genérica | vermelho (`:126`) |
| L1a | 3 | `FirstLoginLinkTest#theFirstLogin…` | `CrmUsers.java:127-130` → sem `user.activated` | vermelho (`:75`) |
| L1b | 3 | idem | `CrmUsers.java:121` → sem `last_seen_at` (INVITED) | vermelho (`:72`) |
| L1c | 3 | idem | `CrmUsers.java:121` → `OffsetDateTime.now(UTC)` no lugar do `Clock` | vermelho (`:73`) |
| L2a | 3 | `#theNextLogin…` | `CrmUsers.java:133` → ACTIVE também publica | vermelho (`:93`) |
| L2b | 3 | idem | `CrmUsers.java:135` → sem `last_seen_at` (ACTIVE) | vermelho (`:94`) |
| L3 | 3 | `#whenTheEventCannotBeWritten…` | `CrmUsers.java:98` → `admit` `NOT_SUPPORTED` | vermelho (`:122`, `ACTIVE` mantido sem evento) |
| L4 | 3 (gêmeo) | `#withTheEventWritable…` | `CrmUsers.java:117` → INVITED não ativa | gêmeo vermelho, ausência verde |
| A4a | 4 | `AccessRefusedTest#someoneVerifiedFromAkeelWithoutAUser…` | `SecurityConfig.java:100-101` → sem `securityLog.record` | vermelho (`:115`) |
| A4d | 4 | idem | `SecurityConfig.java:100` → IP fixo | vermelho (`:117`) |
| A4b | 4 | idem | `CrmUsers.java:106` → sem `app_user` entra | vermelho (`:107`) |
| A4e | 4 | idem (classe inteira) | recusa insere `app_user` INVITED | vermelho (`:48`); 1ª versão verde por não inserir nada (`A4e.log`), refeita como A4e2 |
| A4c | 4 (gêmeo) | `#anInvitedPersonIsAdmitted…` | `CrmUsers.java:105` → INVITED recusado | gêmeo vermelho, ausência verde |
| A5a | 5 | `#anInactiveUserIsRefused…` | `CrmUsers.java:108` → `if (false)` | vermelho (`:66`) |
| A5b | 5 (gêmeo) | `#theSameUserActiveIsAdmitted` | `CrmUsers.java:108` → recusa tudo que não é INVITED | gêmeo vermelho, ausência verde |
| A6a | 6 | `#anActiveUserLinkedToAnotherSub…` | `CrmUsers.java:112` → `if (false)` | vermelho (`:87`) |
| A6b | 6 (gêmeo) | `#anActiveUserLinkedToTheSameSub…` | `CrmUsers.java:112` → recusa qualquer vínculo | gêmeo vermelho, ausência verde |
| V1 | 7 | `SessionViewTest#theSession…`; `SessionAcrossInstancesTest` | `SessionController.java:34` → `name` do token | os 2 vermelhos |
| V2 | 7 | `SessionViewTest`; `NoRoleAuthorizationTest` | `SessionController.java:34` → `is_admin` pela claim `groups` | vermelhos, e `productionCodeDoesNotReadRoleOrGroupClaims` também |
| V3 | 7 | `SessionViewTest#theSession…` | `time_zone` fixo | vermelho (`:53`) |
| V4 | 7 | `SessionViewTest#aCrmAdministratorOutside…` | `is_admin` sempre `false` | vermelho (`:64`) |
| V5 | 7 | `SessionViewTest` (2); `SessionAcrossInstancesTest` | `id` = `sub` do token | os 3 vermelhos |
| V6 | 7 | `BffLoginTest`; `NoRoleAuthorizationTest` | `SessionController.java:23` → `@JsonIgnore` em `time_zone` | os 2 vermelhos |
| V7 | 7 | `SessionContractTest` | `openapi.json:13-15` → sem `is_admin` | vermelho (`:35`) |
| U1 | 8 | `UnauthorizedEncodingTest` | `SecurityConfig.java:84` → sem `setCharacterEncoding(UTF-8)` | vermelho (`:56`) |
| U2 | 8 | idem | `SecurityConfig.java:86` → declara UTF-8, escreve ISO-8859-1 | vermelho (`:58`) |

**Sobreviveu — SJ (= N1 de `reviews/1-03.md`):** `SessionController.java:34-41`, o `orElseThrow` (invalida a sessão,
401) trocado por uma `SessionView` montada do token. As 9 classes: exit 0, 40/0 (`SJ.log`). Nenhum teste cobre
"sessão autenticada de quem não é `app_user` ACTIVE → 401". O critério 4 fica ileso (a recusa ali é no login).
Fechar pede um teste que abra a sessão de um ACTIVE, mude o `status` no banco e espere 401 em `GET /api/session`.

`IdentitySchemaTest` (critério 1) fica fora do critério 10; a sabotagem SK do Revisor já o mostra vermelho.

## QA — N1: a sessão de quem perdeu o acesso (backend `ab774c0`, 2026-11-30, macOS, JDK 25) — Emenda 1

Procedência: ⚠️ relato do QA; logs e diffs em `onda-1/1-03-n1-logs/`. Classe nova
`SessionOfSomeoneWhoLostAccessTest` (3 casos), verde no código real (3/0).

| # | Sabotagem | Resultado |
|---|---|---|
| SJ | o `orElseThrow` de `SessionController.session` trocado por sessão montada do token (`SJ.diff` do B1) | 2 vermelhos por asserção (`expected: 401 but was: 200`); gêmeo verde |
| SX | `CrmUsers.activeBySubject`: `eq(ACTIVE)` → `ne(ACTIVE)` | 3 vermelhos, gêmeo incluído (`expected: 200 but was: 401`) |
| SK | sem `session.invalidate()` no `SessionController` | 2 vermelhos (`the session row once access is lost`: linha em `spring_session` ficou) |

Restaurado: 3/0. Classes de sessão e login no repositório real: 39 testes, 0 falhas, 1 erro de ambiente
(`FirstLoginLinkTest`: o contêiner do Keycloak não subiu com a máquina carregada; sozinha, 4/0).
