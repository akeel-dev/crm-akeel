# Módulos do backend

Dono: Arquiteto. Atualizado: 2026-11-25 (portão da Onda 0; backend no commit `46e767a`).

Conferido com o teste de arquitetura em 2026-11-25, commit 46e767a: `[ModularityTest] módulos detectados (2): identity, platform` · `ModularityTest` 2/0 · `StorageConfigTest` 2/0 · `ArchitectureTest` 12/0 · `Tests run: 16, Failures: 0, Errors: 0, Skipped: 0` · `BUILD SUCCESS` · exit 0 (comando `comandos.arquitetura`, clone de diretório único fixado em `46e767a`). Os dois módulos do diagrama (`identity`, `platform`) batem com a lista do teste.

**Fonte do que existe:** a linha `[ModularityTest] módulos detectados` acima, os pacotes de
`src/main/java` e os `import` entre eles, medidos no mesmo clone. A cada módulo novo, o Arquiteto
confere que esta lista e a do teste batem; divergência é achado.

**Fonte do que vai existir:** spec §4.3 (22 módulos) e ADR 0001, decisão 3 (`platform`, com um
subpacote por adaptador). Um pacote de topo fora dessa lista deixa o `ModularityTest` vermelho.

## Existe

| Módulo | Pacote | Desde |
|---|---|---|
| (raiz) | `br.com.akeel.crm` (`CrmApplication`) | 0-05 |
| `identity` | `br.com.akeel.crm.identity` (login BFF, sessão, renovação do token, `GET /api/session`) | 0-09 |
| `platform` | `br.com.akeel.crm.platform` (`RunModes`, `RunModeConfig`: modos `api`, `worker`, `migrate`) | 0-10 |
| `platform` | `br.com.akeel.crm.platform.openapi` (springdoc 3.1.0, `/v3/api-docs`, sem Swagger UI) | 0-08 |
| `platform` | `br.com.akeel.crm.platform.jobs` (fachada do db-scheduler, `RecurringJob`; `@NamedInterface("jobs")`) | 0-10, interface na 0-11, `RecurringJob` na 0-12 |
| `platform` | `br.com.akeel.crm.platform.ids` (`IdGenerator`, UUIDv7; `@NamedInterface("ids")`) | 0-11 (correção N2) |
| `platform` | `br.com.akeel.crm.platform.mail` (e-mail do sistema por fila, `mail_delivery`) | 0-11 |
| `platform` | `br.com.akeel.crm.platform.events` (`DomainEvents.publish` na `outbox_event`, repasse no `worker`, registro do Spring Modulith) | 0-12 |
| `platform` | `br.com.akeel.crm.platform.storage` (`ObjectStorage`: URL pré-assinada, multipart, CORS do bucket; `@NamedInterface("storage")`) | 0-13 |

Dependências medidas por `import br.com.akeel.crm.…` em `46e767a` (nenhuma referência por nome
qualificado fora de `import`, exceto o `META-INF/spring.factories`, que registra
`platform.events.WorkerEventStaleness`):

- `CrmApplication` → `platform` (`RunModes`)
- `platform.jobs` → `platform` (`RunModes`)
- `platform.mail` → `platform` (`RunModes`), `platform.jobs` (`JobDefinition`, `JobScheduler`, `RetryPolicy`), `platform.ids` (`IdGenerator`)
- `platform.events` → `platform.jobs` (`RecurringJob`), `platform.ids` (`IdGenerator`)
- `identity`, `platform.openapi` e `platform.storage` não importam nenhum outro pacote do CRM.

As setas dentro de `platform` ligam subpacotes do **mesmo** módulo: o `ModularityTest` não as
policia (só olha entre módulos). As interfaces nomeadas `jobs`, `ids` e `storage` são o que um
módulo de domínio poderá usar. `platform.mail` (`SystemMail`) e `platform.events`
(`DomainEvents`) não têm `@NamedInterface`. Medido em 2026-11-25 no clone em `46e767a`, com uma
classe de sonda `deals.SondaUso` (campos `DomainEvents` e `SystemMail`), removida depois:
`ModularityTest` vermelho, `Module 'deals' depends on non-exposed type
br.com.akeel.crm.platform.events.DomainEvents within module 'platform'!` e o mesmo para
`SystemMail`. Logo, a primeira story de domínio que publicar evento ou mandar e-mail precisa
declarar `@NamedInterface` em `platform.events` e `platform.mail`. Para `events`, o Revisor achou o
mesmo na reconferência da 0-12 (`reviews/0-12.md` N9, inclusive para o consumidor `DomainEvent`).

## Existe e vai existir

```mermaid
flowchart TB
  app["CrmApplication<br/>(existe)"]

  identity["identity<br/>(existe)<br/>único que lê claims do token (P-19)"]

  subgraph platform["platform (existe)"]
    runmodes["platform<br/>RunModes (existe)"]
    openapi["platform.openapi<br/>(existe)"]
    jobs["platform.jobs<br/>@NamedInterface jobs<br/>único com db-scheduler (existe)"]
    ids["platform.ids<br/>@NamedInterface ids<br/>UUIDv7 (existe)"]
    mail["platform.mail<br/>único com SMTP (existe)"]
    events["platform.events<br/>único com ApplicationEventPublisher (existe)"]
    storage["platform.storage<br/>@NamedInterface storage<br/>único com AWS SDK (existe)"]
  end

  subgraph dominio["módulos da spec §4.3 ainda vazios"]
    access["access"]
    pipelines["pipelines"]
    deals["deals"]
    activities["activities"]
    contacts["contacts"]
    leads["leads"]
    fields["fields"]
    views["views"]
    timeline["timeline"]
    catalog["catalog"]
    proposals["proposals"]
    billing["billing"]
    projects["projects"]
    reporting["reporting"]
    automation["automation"]
    integration["integration"]
    whatsapp["whatsapp"]
    notifications["notifications"]
    data["data"]
    audit["audit"]
    privacy["privacy"]
  end

  app --> runmodes
  jobs --> runmodes
  mail --> runmodes
  mail --> jobs
  mail --> ids
  events --> jobs
  events --> ids

  classDef futuro stroke-dasharray: 5 5,color:#777;
  class access,pipelines,deals,activities,contacts,leads,fields,views,timeline,catalog,proposals,billing,projects,reporting,automation,integration,whatsapp,notifications,data,audit,privacy futuro;
```

Cada seta é um `import` medido em `46e767a`. Os módulos de domínio aparecem tracejados e sem
seta: nenhum existe. As dependências entre eles entram quando o código as criar, conferidas
contra o `ModularityTest`.

## Vai existir na Onda 1

Acrescentado em 2026-11-30 (story 1-01). Fonte: `docs/adr/0005-nucleo-de-vendas.md`, item 1,
aceito pelo Pedro em 2026-11-30 com D1–D10 (`planning/decisoes/2026-11-30.md §3`). *Substitui, em
2026-11-30:* "(proposto, não aceito)". **Nada desta seção existe:** módulos e setas são a direção
permitida pelo ADR, não `import` medido. Quando o código as criar, passam para "Existe", conferidas
contra a linha `[ModularityTest] módulos detectados` e contra a tabela de dependências do teste
(`ModularityTest.every_domain_module_depends_only_on_what_its_row_of_the_dependency_table_allows`,
backend `8cdc538`), que imprime as dependências medidas na linha `[ModularityTest] direct
dependencies of domain modules`.

Uma seta `A -.-> B` quer dizer "A pode depender de B" (a mesma direção do `import`). As portas
(interfaces no pacote base do módulo de baixo, implementadas pelo de cima) aparecem como rótulo: a
dependência de tipos continua de cima para baixo. `platform` entra pelas interfaces nomeadas
(`ids`, `events`, `jobs`, `storage` e a nova `web`); as setas para ele foram omitidas para o grafo
caber, e todo módulo abaixo pode usá-lo.

```mermaid
flowchart TB
  deals["deals<br/>negócio, histórico de etapas, motivos de perda,<br/>sugestões do modal; implementa as portas"]
  pipelines["pipelines<br/>funis, etapas, catálogo de campos obrigatórios<br/>porta: conteúdo da etapa e do funil"]
  contacts["contacts<br/>pessoa e organização mínimas"]
  activities["activities<br/>atividades, tipos, estado do próximo passo<br/>porta: item com atividades"]
  timeline["timeline<br/>nota mínima<br/>porta: item com notas"]
  identity["identity (existe)<br/>company, app_user, user_preference,<br/>monta o Viewer"]
  access["access<br/>grupos, conjuntos, follower,<br/>predicado único e checagem de permissão"]
  audit["audit<br/>security_log, gravação síncrona"]
  platform["platform (existe)<br/>ids · events · jobs · storage · web (nova)"]

  deals -.-> pipelines
  deals -.-> contacts
  deals -.-> activities
  deals -.-> timeline
  deals -.-> identity
  deals -.-> access
  deals -.-> audit
  pipelines -.-> activities
  pipelines -.-> identity
  pipelines -.-> access
  pipelines -.-> audit
  contacts -.-> activities
  contacts -.-> identity
  contacts -.-> access
  contacts -.-> audit
  activities -.-> identity
  activities -.-> access
  activities -.-> audit
  timeline -.-> identity
  timeline -.-> access
  timeline -.-> audit
  identity -.-> access
  identity -.-> audit
  audit -.-> platform
  access -.-> platform

  classDef futuro stroke-dasharray: 5 5,color:#777;
  class deals,pipelines,contacts,activities,timeline,access,audit futuro;
```

**Sem ciclo, conferido à mão no grafo acima** e, desde o backend `8cdc538`, guardado pela tabela de dependências do `ModularityTest` (*substitui, em 2026-11-30:* "não há teste ainda"): ordem topológica `platform` →
`audit`, `access` → `identity` → `activities`, `timeline` → `contacts` → `pipelines` → `deals`; toda
seta aponta para um módulo mais à esquerda nessa ordem. Os pares que a spec obriga a conversar na
mesma transação e por onde passam:

| Par | Direção | Pelo quê |
|---|---|---|
| `deals` ↔ `activities` | `deals` → `activities` | ganho, perda, exclusão e restauração chamam a API de `activities`; a próxima atividade volta para `deals` pela porta "item com atividades" |
| `pipelines` ↔ `deals` | `deals` → `pipelines` | excluir etapa ou funil com negócios chama a porta "conteúdo da etapa e do funil", implementada por `deals` |
| `pipelines` → tipo de atividade | `pipelines` → `activities` | validação de `next_step_activity_type_id` |
| `identity` ↔ `access` | `identity` → `access` | `access` não conhece `app_user`; recebe o `Viewer` montado por `identity` |
| `deals` → `contacts`, `deals` → `timeline` | direto | pessoa e organização do formulário; nota fixada da perda (a nota devolve "houve ação" pela porta "item com notas") |
| quem grava `security_log` | todos → `audit` | chamada síncrona, na transação de quem age |

`leads`, `data` e os demais módulos da §4.3 continuam tracejados e sem seta na seção anterior:
não nascem na Onda 1.

## As regras que o teste guarda

`comandos.arquitetura` roda três classes: `ModularityTest` (5 testes), `ArchitectureTest`
(18 entradas `@ArchTest`) e `StorageConfigTest` (2 testes), desde o backend `8cdc538`. *Substitui, em
2026-11-30:* "`ModularityTest` (2 testes), `ArchitectureTest` (12 entradas `@ArchTest`)".

| Regra | Teste |
|---|---|
| Sem ciclo entre módulos e sem acesso a pacote interno de outro módulo | `ModularityTest.modules_verify_without_cycles_or_internal_access` (`ApplicationModules.verify()`) |
| Pacote de topo só da §4.3 ou `platform` | `ModularityTest.every_top_level_package_is_a_module_of_the_spec_or_platform` |
| Cada módulo de domínio depende só dos módulos da sua linha na tabela do ADR 0005 item 1 (tabela no teste); módulo de domínio sem linha é acusado; `platform` só pelas interfaces nomeadas `ids`, `events`, `jobs`, `storage` e `web` | `ModularityTest.every_domain_module_depends_only_on_what_its_row_of_the_dependency_table_allows` |
| `platform` expõe `ids`, `jobs`, `storage` e `events` e nenhuma interface nomeada fora de `ids`, `events`, `jobs`, `storage`, `web` (`openapi` e `mail` fechados) | `ModularityTest.platform_exposes_events_to_domain_modules_and_keeps_its_other_packages_closed` (vermelho até o `package-info.java` de `platform.events`, do Dev da 1-03) |
| Cada `create table` das migrações é nomeado em `src/main/java` por no máximo um pacote de topo (`name("t"`, `table("t"`, `from/join/into/update/truncate t`) | `ModularityTest.every_table_is_named_in_code_by_one_top_level_package_at_most` |
| Sem `@Scheduled`/`@Schedules`, direto ou meta-anotado | `ArchitectureTest.no_scheduled_methods` |
| `Timer`, `Executors`, `new Thread` e `Thread.ofVirtual/ofPlatform/startVirtualThread` só em `platform..` | `ArchitectureTest.no_loose_threads_outside_platform` |
| db-scheduler (`com.github.kagkarlsson..`) só em `platform.jobs..` | `ArchitectureTest.db_scheduler_only_in_platform_jobs` |
| AWS SDK (`software.amazon.awssdk..`) só em `platform.storage..` | `ArchitectureTest.aws_sdk_only_in_platform_storage` |
| `jakarta.mail` e `org.springframework.mail` só em `platform.mail..` | `ArchitectureTest.smtp_only_in_platform_mail` |
| Só `platform.events` depende de `ApplicationEventPublisher` ou chama `publishEvent` (ADR 0002) | `ArchitectureTest.only_platform_events_uses_the_application_event_publisher` |
| Consumidor do envelope `DomainEvent` com `@EventListener`/`@TransactionalEventListener` é `@ApplicationModuleListener` (ADR 0002) | `ArchitectureTest.domain_event_consumers_are_application_module_listeners` |
| `jakarta.persistence` só em pacotes listados (lista vazia) | `ArchitectureTest.jpa_only_in_listed_packages` |
| Claims do token só em `identity` (ADR 0001, P-19) | `ArchitectureTest.only_identity_reads_token_claims` |
| Sem back-channel logout (ADR 0003, emenda §15) | `ArchitectureTest.no_oidc_back_channel_logout` |
| Sem `com.agui` (ADR 0004) | `ArchitectureTest.no_ag_ui_java_sdk` |
| `archRule.failOnEmptyShould` não desligado e a importação acha `CrmApplication` | `ArchitectureTest.archunit_does_not_hide_empty_rules` |
| Todo caminho de `backend/openapi/openapi.json` começa com `/api/v1/`, salvo a lista fechada `/api/session` e `/logout` (desvio D7), e cada exceção ainda existe no contrato. Depende de o `OpenApiContractTest` manter o arquivo igual ao springdoc | `ArchitectureTest.every_api_path_is_versioned_except_the_session_endpoints` |
| Fora de `platform..`, nenhum campo `double`/`float`/`Double`/`Float` (também como argumento de tipo genérico ou componente de array) | `ArchitectureTest.no_floating_point_fields_outside_platform` |
| Fora de `platform..`, nenhum parâmetro ou retorno com esses tipos | `ArchitectureTest.no_floating_point_parameters_or_returns_outside_platform` |
| Ninguém chama `now` de `java.time` sem `Clock` (inclusive `now(ZoneId)`), `System.currentTimeMillis`, `new Date()` nem `Calendar.getInstance` | `ArchitectureTest.nothing_reads_the_system_clock` |
| `Clock.system*`/`tick*` e `InstantSource.system` só em `CrmApplication` | `ArchitectureTest.only_the_clock_bean_creates_a_system_clock` |
| Fora de `platform..`, nenhum `now(Clock)` de tipo de `java.time` que não seja `Instant` | `ArchitectureTest.outside_platform_local_dates_and_times_come_from_an_instant_and_the_viewer_zone` |
| Nenhum host de provedor de S3 em `src/main` | `StorageConfigTest.no_provider_host_in_src_main` |
| `crm.storage.endpoint` sem padrão nos arquivos de configuração | `StorageConfigTest.storage_endpoint_has_no_default_in_config_files` |
