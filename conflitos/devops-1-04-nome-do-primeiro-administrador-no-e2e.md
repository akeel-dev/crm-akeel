# Conflito — devops: o e2e espera o nome do Keycloak, e o primeiro administrador tem o nome que a semente grava

Aberto por: devops. Data: 2026-11-30. Story: 1-04. Estado: aberto

## O que está em conflito

O critério 1 da 1-04 pede que, com `CRM_BOOTSTRAP_ADMIN_EMAIL` igual à pessoa de teste que o e2e usa
(`ana.vendedora@akeel.com.br`), "o e2e da homologação (`deploy/homologacao/e2e.sh`) continua verde".
Não continua, e o motivo não está em nenhum arquivo do DevOps:

- A semente do primeiro administrador (backend `5f39770`, `CrmUsers.seedFirstAdministrator`, chamado por
  `FirstAdministrator`) grava o `app_user` com `name = ana.vendedora` (a parte local do e-mail). No
  primeiro login (`CrmUsers.admit`), o `INVITED → ACTIVE` não toca no nome.
- A sessão lê o nome do CRM (critério 7 da 1-03; conflito `qa-1-03-nome-da-sessao-entre-instancias.md`,
  resolvido assim pelo Orquestrador).
- O e2e do frontend (`2667539`, `frontend/e2e/session.spec.ts` linhas 48 e 103, e o primeiro teste)
  espera ver `Ana Vendedora Fictícia` (o nome do Keycloak, `USERS.akeel.name` em `e2e/support/stack.ts`).

O mesmo vale para o e2e local de desenvolvimento: `frontend/playwright.config.ts` também sobe o backend
com `CRM_BOOTSTRAP_ADMIN_EMAIL: 'ana.vendedora@akeel.com.br'` (leitura; não rodei o e2e local).

## Evidência

2026-11-30, `MacBook-Air-de-Maria`, homologação local com backend `ab774c0` e frontend `2667539`
(manifesto novo), `sh deploy/deploy.sh homologacao-local` exit 0 e `verificar.sh` todo `ok`:

```
$ docker compose -p crm-akeel-homologacao exec -T postgres psql -U postgres -d crm -tAc \
    "select email, name, status, is_admin, keycloak_sub is not null from app_user"
ana.vendedora@akeel.com.br|ana.vendedora|ACTIVE|t|t

$ sh deploy/homologacao/e2e.sh
  3 failed
    [chromium] › e2e/session.spec.ts:25:1 › an Akeel user signs in through the identity provider with the configured client and sees their name
    [chromium] › e2e/session.spec.ts:41:1 › the session cookie is HttpOnly, Secure and SameSite=Lax and no token reaches the browser
    [chromium] › e2e/session.spec.ts:97:1 › signing out goes through the identity provider end session and the next visit asks for credentials again
  5 passed (24.8s)
```

Página no momento da falha (`error-context.md` do Playwright): o banner mostra `ana.vendedora`, o botão
"Sair" e a navegação, ou seja, a SPA carregou e a sessão existe; só o nome difere.

**Não é a CSP:** o mesmo e2e com o proxy sem os cabeçalhos novos (template do `HEAD` do raiz) dá as
mesmas 3 falhas e 5 passam. E uma sonda Playwright à parte (login, `/`, uma rota, "Sair") registrou 0
violações de CSP; a mesma sonda com `style-src 'none'` registrou 8 (controle).

## O que eu proponho

Uma de três, a escolher pelo Orquestrador:

1. **QA** (`frontend/e2e/**`): o e2e espera, para o primeiro administrador, o nome que o CRM tem
   (`ana.vendedora`), ou lê o nome esperado de `GET /api/session` em vez de fixar o do Keycloak.
2. **Planejador + Dev**: a semente aceita um nome (por exemplo, `CRM_BOOTSTRAP_ADMIN_NAME`), e o DevOps
   passa `Ana Vendedora Fictícia` na homologação e o Dev no `playwright.config.ts`.
3. **Planejador + Dev**: no primeiro login do primeiro administrador (`INVITED → ACTIVE`), o nome vem do
   token. Contraria a resolução do conflito `qa-1-03-nome-da-sessao-entre-instancias.md` para o caso
   geral; só valeria para a semente.

Até a resolução, o critério 1 da 1-04 fica com a parte de infraestrutura verde (variável no `api`,
`app_user` com `is_admin = true`, checagem `[admin]`) e o e2e com 3 vermelhos que não são do DevOps.

## Resolução

