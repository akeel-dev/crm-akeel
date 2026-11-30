# Conflito — dev: o teste do contrato no frontend fixa a sessão antiga

Aberto por: dev. Data: 2026-11-30. Story: 1-03. Estado: resolvido (Orquestrador, 2026-11-30)

## O que está em conflito

O critério 7 da 1-03 põe em `GET /api/session` os campos `id`, `name`, `email`, `is_admin` e
`time_zone`; o `SessionContractTest` do backend (QA, `de797ce`) exige exatamente esses cinco no
`backend/openapi/openapi.json`, e o contrato regenerado os tem.

O teste do frontend `frontend/test/api-contract.test.ts`, caso "describes GET /api/session returning
name and email, and POST /logout", exige que `SessionView` tenha **só** `email` e `name`. Ele é
caminho do QA (`frontend/test/**`), e a 1-03 não o lista. Copiar o contrato novo para
`frontend/openapi/openapi.json` (como o despacho pede) deixa esse teste vermelho; não copiar deixa o
`cmp backend/openapi/openapi.json frontend/openapi/openapi.json` de `comandos.suite` diferente.
Uma das duas metades de `comandos.suite` fica vermelha até o teste do frontend mudar.

## Evidência

2026-11-30, máquina do Pedro (macOS, Node do `time.yml`), com o contrato novo copiado para
`frontend/openapi/openapi.json`:

```
(cd frontend && npm test)  -> exit=1
FAIL |node| test/api-contract.test.ts > versioned copy of the API contract > describes GET /api/session returning name and email, and POST /logout
AssertionError: expected [ 'email', 'id', 'is_admin', …(2) ] to deeply equal [ 'email', 'name' ]
Test Files  1 failed | 18 passed (19)
     Tests  1 failed | 278 passed (279)
```

O Dev desfez a cópia (`frontend/` sem mudança, nada commitado nele) e parou nesse ponto.

## O que eu proponho

O QA troca a expectativa desse caso para os cinco campos da sessão (`email`, `id`, `is_admin`,
`name`, `time_zone`). Depois, o Dev (ou quem o Orquestrador indicar) copia
`backend/openapi/openapi.json` para `frontend/openapi/openapi.json`, roda `(cd frontend && npm test)`
e o `cmp`. Dono do artefato que muda: QA (`frontend/test/**`); a 1-03 precisa listar esse arquivo
no papel do QA.

## Resolução


## Resolução

Orquestrador, 2026-11-30. O critério 7 da 1-03 vence: a sessão vem do CRM (`id`, `name`, `email`, `is_admin`, `time_zone`). **QA** alinha o teste antigo à story; depois, **Dev** copia o contrato para o frontend e mede `cmp` e `npm test`.
