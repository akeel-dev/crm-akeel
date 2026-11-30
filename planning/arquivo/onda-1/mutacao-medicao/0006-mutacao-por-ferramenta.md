# ADR 0006 — A mutação da Emenda 1 roda por story com PIT (backend) e Stryker (frontend), só nas classes e arquivos alterados, com timeout largo no PIT e incremental no Stryker

Dono: Arquiteto. Data: 2026-11-30. Estado: proposto

Responde ao item 3 da Emenda 1 do `TIME.md` ("até o Arquiteto medir a ferramenta neste projeto, o ritual
manual segue valendo") e a `planning/decisoes/2026-11-30.md §4`.

## Contexto

A Emenda 1 troca o ritual manual de sabotagem (cerca de 50 min de QA e Revisor na 1-03) por mutação por
ferramenta nas classes alteradas pela story, e pede a medição antes. Stack (ADR 0001): Spring Boot 4.2 em
JDK 25, testes de integração que sobem a aplicação com PostgreSQL e Keycloak em Testcontainers; frontend
Vite + Vitest 5 em Node 26.

**Medições** (2026-11-30, máquina do Pedro: Apple M1, 8 núcleos, 8 GB; macOS 26.6.2; Docker 29.7.2 com
4 GB; Maven 3.9.16 sobre OpenJDK 25.0.5.1; Node 26.13.1). Clones descartáveis em
`scratchpad/arq-mutacao/`; backend em `166f19e` (rodadas 1 a 5) e `ab774c0` (rodada 6), frontend em
`2667539`. PIT 1.30.2 + `pitest-junit5-plugin` 1.2.3, mutadores `DEFAULTS`, `threads=2`. Stryker 10.1.1 +
`@stryker-mutator/vitest-runner` 10.1.1.

Alvo do backend: `CrmUsers`, `SessionController`, `SecurityConfig`, `FirstAdministrator` (1-03), 40 mutantes.

| # | Testes candidatos | Timeout | Tempo | Mortos | Timeout | Erro | Sobreviveu | Sem cobertura |
|---|---|---|---|---|---|---|---|---|
| — | linha de base: as 9 classes do QA, `teste_unico` | — | 87 s (40 testes) | | | | | |
| 1 | as 9 classes do QA | padrão (1,25×t + 4 s) | 1.916 s (31,9 min) | 27 | 6 | 0 | 3 | 4 |
| 2 | `identity.*Test` (20 classes) | padrão | 2.354 s (39,2 min) | 13 | 15 | 7 | 1 | 4 |
| 3 | as 9 classes do QA | `timeoutConstant=180000` | 601 s (10,0 min) | 31 | 0 | 0 | 5 | 4 |
| 4 | `identity.*Test` (20 classes) | idem | 710 s (11,8 min) | 34 | 0 | 0 | 2 | 4 |
| 5 | suíte inteira (`br.com.akeel.crm.*`, 141 testes) | idem | 1.578 s (26,3 min; 6,7 min só de cobertura) | 35 | 0 | 0 | 1 | 4 |
| 6 | `identity.*Test` (21 classes, com o teste do N1), só `SessionController` (5 mutantes) | idem | 160 s | 4 | 0 | 0 | 1 | 0 |

- **Compatibilidade:** o PIT roda com JDK 25, JUnit 6.1 e a suíte com Testcontainers sem mudança em teste.
- **Timeout padrão é inválido aqui.** Um minion novo sobe de novo PostgreSQL e Keycloak (~60 s), o que
  estoura o timeout calculado sobre testes já aquecidos; o minion morre, o próximo também, em cascata. Na
  rodada 1, `SecurityConfig:80` e `:117` saíram TIMED_OUT (contados como mortos) e na 3 sobreviveram; na 2,
  22 dos 40 viraram TIMED_OUT ou RUN_ERROR e o placar "88%" era falso. Com `timeoutConstant=180000`, zero
  timeouts e o tempo caiu a um terço.
- **O SJ (N1 da 1-03) aparece como NO_COVERAGE, não como SURVIVED:** os 4 mutantes de
  `SessionController.lambda$session$0` (linhas 36, 37, 39, 40) em todas as rodadas 1 a 5. Com o teste do N1
  (`ab774c0`, rodada 6), 3 morrem; sobrevive a remoção de `SecurityContextHolder.clearContext()` (linha 39),
  provável equivalente (o contexto é por requisição), não verificado.
- **Os testes candidatos importam.** Com as 9 classes, sobrevivem `SecurityConfig:71`, `:77`, `:80`, mortos
  por `TokenRefreshTest` e `OidcLogoutTest` (rodada 4); `:117` só morre pelo `OpenApiContractTest`, fora do
  pacote (rodada 5). `FirstAdministrator:25` (`indexOf('@') < 1` → `<= 1`) sobrevive em todas.
- **`withHistory` não existe mais no PIT aberto:** `History has been enabled but no history plugin has been
  installed/activated … arcmutate_history` (rodada 2, primeira tentativa). Incremental e análise por diff do
  git no PIT são do Arcmutate (comercial).

Alvo do frontend: `src/api/client.ts`, 77 mutantes, 68 testes cobrindo.

| Rodada | Tempo | Mortos | Timeout | Sobreviveu | Sem cobertura | Placar |
|---|---|---|---|---|---|---|
| completa, junto com o PIT | 149 s | 54 | 9 | 12 | 2 | 81,82% |
| completa, sozinha (`--incremental`, primeira) | 91 s | 54 | 10 | 11 | 2 | 83,12% |
| incremental, nada mudou | 16 s (77/77 reaproveitados) | | | | | 83,12% |
| incremental, uma linha mudada em `problemDetail` | 20 s (69/77 reaproveitados) | | | | | 83,12% |
| completa, só por linha de comando (sem arquivo de configuração) | 66 s | 55 | 7 | 13 | 2 | 80,52% |

- O "Timeout" do Stryker oscila: `client.ts:17-18` (o cancelamento de `onApiFailure`) e `:47` saíram
  Timeout numa rodada e Survived noutra.
- Sobreviventes estáveis: `problemDetail` (linhas 27, 30, 31: corpo sem `json`, sem `detail` ou `detail`
  em branco) e o cancelamento de `onApiFailure`.
- Custo de instalação: 2 devDependencies; `package-lock.json` +2.780 linhas.

## Decisão

1. **Por story, nas zonas onde a Emenda 1 vale**, o Dev roda a mutação nas classes de `src/main/java` e nos
   arquivos de `src/` que a story alterou, depois do verde. O relatório vai para o Revisor.
2. **Backend:** `pitest-maven` 1.30.2 com `pitest-junit5-plugin` 1.2.3 no `pom.xml` (só `<build>`), com
   `-Duser.timezone=UTC` nos minions, `timestampedReports=false`, saídas HTML e XML. Na linha de comando,
   `threads=2` e `timeoutConstant=180000` (obrigatório; ver Contexto). Testes candidatos: os do módulo
   tocado (`br.com.akeel.crm.<módulo>.*`) mais os que a story nomear. A suíte inteira como candidata fica
   para o portão.
3. **Frontend:** `@stryker-mutator/core` e `@stryker-mutator/vitest-runner` 10.1.1 como devDependencies, sem
   arquivo de configuração (tudo na linha de comando), com `--incremental`.
4. **O que o Revisor lê:** no PIT, **SURVIVED e NO_COVERAGE** contam como sobrevivente (o SJ foi
   NO_COVERAGE). TIMED_OUT e RUN_ERROR não contam como morto: são "inconclusivo" e pedem nova rodada. No
   Stryker, Survived e NoCoverage contam; Timeout é inconclusivo. Mutante equivalente é declarado pelo Revisor
   no achado, com o motivo.
5. **O ritual manual fica** para SQL, configuração, contrato OpenAPI e regras de arquitetura (a ferramenta
   não muta isso), como a Emenda 1 já diz.
6. **Sem limiar de placar** (`mutationThreshold`, `thresholds.break`): o julgamento é do Revisor, mutante a
   mutante.

## Alternativas consideradas

| Alternativa | Por que não agora | Gatilho que a faria valer |
|---|---|---|
| Ritual manual (a mais barata em instalação) | ~50 min de pessoas por story na 1-03; a ferramenta faz em ~10-12 min de máquina e achou os mesmos buracos (SJ) | — |
| Só no portão | o achado chega uma onda depois; a Emenda 1 pede a evidência por story | se a rodada por story passar de 20 min de forma recorrente |
| CI noturno, suíte inteira candidata | 26 min para 4 classes; para as 55 classes de `src/main`, não medido (⚠️ estimativa: horas). O CI não foi medido | quando o CI tiver Docker e o Revisor precisar de visão do sistema todo |
| Incremental no PIT (`withHistory`) | exige Arcmutate (licença paga) | se o custo por story passar de 20 min e a licença for aprovada pelo Pedro |
| Testcontainers com reuso entre minions | mexe no suporte de teste (QA) e no estado compartilhado do Keycloak | se o timeout largo não bastar |
| Suíte inteira candidata por story | 26 min contra 12; só ganhou 1 mutante (`SecurityConfig:117`, contrato) | se sobreviventes "falsos" (mortos por teste de outro pacote) virarem ruído para o Revisor |

## Guardado por

Nada automático: não há limiar e a regra é de processo. O que fica vermelho: um mutante SURVIVED ou
NO_COVERAGE numa classe de `rigor_completo_em` sem achado do Revisor é falha da revisão, conferida no
portão pelo relatório anexado. Sem esse relatório na story, a Emenda 1 item 3 não está cumprida.

## Consequências para o time

- **Dev** (`backend/pom.xml`, `frontend/package.json`, `frontend/package-lock.json`): acrescentar o plugin
  e as duas devDependencies. Nada em código de produto.
- **DevOps** (`frontend/.gitignore`): `reports/` e `.stryker-tmp/`. O `backend/target/` já é ignorado.
- **Orquestrador:** o relatório (`target/pit-reports/` e `reports/mutation/`) é copiado para
  `planning/arquivo/<story>-mutacao/`, que já é caminho dele.
- **Modo selvagem:** na zona B a mutação não roda (`planning/emergencia/REGRAS.md §5`); na zona A roda
  como acima.
- **Proposta para o `time.yml`** (o humano grava):

```yaml
  # ADR 0006. {classes}: FQN das classes de src/main/java alteradas, separadas por vírgula, com * no fim
  # de cada uma (pega lambdas e classes aninhadas). {testes}: br.com.akeel.crm.<módulo>.* do módulo tocado,
  # mais os que a story nomear. Saída em backend/target/pit-reports/ (index.html, mutations.xml).
  mutacao_backend: "(cd backend && ./mvnw -B test-compile org.pitest:pitest-maven:mutationCoverage -DtargetClasses='{classes}' -DtargetTests='{testes}' -Dthreads=2 -DtimeoutConstant=180000)"
  # {arquivos}: arquivos de src/ alterados, separados por vírgula. Saída em frontend/reports/mutation/.
  mutacao_frontend: "(cd frontend && npm run generate:api && npx stryker run --testRunner vitest --coverageAnalysis perTest --incremental --reporters clear-text,html,json --mutate '{arquivos}')"
```

  Para derivar `{classes}` do diff da story:
  `git -C backend diff --name-only --diff-filter=AM {base}..HEAD -- src/main/java | grep -v package-info | sed -e 's#src/main/java/##' -e 's#\.java$#*#' -e 's#/#.#g' | paste -sd, -`
  No diff inteiro da 1-03 (`8cdc538..166f19e`) isso dá 11 classes em 4 módulos (`access`, `audit`,
  `identity`, `platform`), não as 4 medidas: a rodada por story da 1-03 inteira não foi medida (⚠️ estimativa:
  20 a 30 min, pela rodada 4 e pela rodada 5).
