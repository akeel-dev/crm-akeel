# Conflito — dev: o nome da sessão vem do Keycloak num teste e do CRM no outro

Aberto por: dev. Data: 2026-11-30. Story: 1-03. Estado: resolvido (Orquestrador, 2026-11-30)

## O que está em conflito

Dois testes do QA (`de797ce`) pedem coisas que não cabem juntas no `name` de `GET /api/session`:

- `SessionViewTest.theSessionComesFromTheCrmUserAndAKeycloakAdministratorWithoutIsAdminIsNotAnAdministrator`
  (critério 7): a pessoa se chama "Teresa Doperfil" no Keycloak e "Teresa Nome Do Crm" no
  `app_user`; a sessão tem de responder `name = "Teresa Nome Do Crm"`, **no primeiro login**.
- `SessionAcrossInstancesTest.aSessionCreatedOnAIsRecognisedByB` (classe antiga, alterada em
  `de797ce` só para chamar `CrmPeople.member`): a pessoa se chama "Alice Compartilhada" no Keycloak;
  `CrmPeople.member` → `NewPerson.invited` grava no `app_user` o nome "Pessoa pessoa-xxxxxxxx"; o
  teste ainda exige `containsEntry("name", "Alice Compartilhada")`, também no primeiro login.

Ler o nome do CRM (critério 7: "nome … lidos do CRM") deixa o segundo vermelho; ler do token deixa o
primeiro vermelho e contraria o critério. Copiar o nome do token para o `app_user` no primeiro login
também deixa o primeiro vermelho. O Dev seguiu o critério 7 e não mexeu no teste.

## Evidência

2026-11-30, máquina do Pedro (macOS, JDK 25.0.5.1), backend com a implementação da 1-03:

```
./mvnw -B test -Dtest='CsrfTest,SessionAcrossInstancesTest,AuthorizedClientRequiredTest,TokenRefreshTest,KeycloakSessionEndTest,ClientSecretConfigTest,SessionTimeoutTest,OidcLogoutTest'
[ERROR] SessionAcrossInstancesTest.aSessionCreatedOnAIsRecognisedByB:58
Expecting map: ...
  ["name"="Pessoa pessoa-03fb41cd" (expected: "Alice Compartilhada")]
Tests run: 29, Failures: 1
```

e, na mesma árvore, `SessionViewTest` 2/2 verde.

## O que eu proponho

O QA troca, em `SessionAcrossInstancesTest.aSessionCreatedOnAIsRecognisedByB`, a expectativa
`containsEntry("name", "Alice Compartilhada")` pelo nome do `app_user` (por exemplo, o `name()` de
`CrmPeople.shared().require(user)`), ou convida a pessoa com `NewPerson.invited(user).name("Alice
Compartilhada")` em vez de `CrmPeople.member`. Dono do artefato: QA (`backend/src/test/**`).

## Resolução


## Resolução

Orquestrador, 2026-11-30. O critério 7 da 1-03 vence: a sessão vem do CRM (`id`, `name`, `email`, `is_admin`, `time_zone`). **QA** alinha o teste antigo à story; depois, **Dev** copia o contrato para o frontend e mede `cmp` e `npm test`.
