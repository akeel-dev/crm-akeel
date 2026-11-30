# Conflito — dev: o e2e local não sobe o backend desde que `crm.storage.*` virou obrigatório

Aberto por: dev. Data: 2026-11-30. Story: 1-02 (critério 7). Estado: resolvido (Orquestrador, 2026-11-30)

## O que está em conflito

O critério 7 da 1-02 pede "`npm run e2e` continua verde". Ele já não estava verde antes desta story:
o `webServer` do backend em `frontend/playwright.config.ts` não passa a configuração de armazenamento
que o backend passou a exigir em `5e501d7` (2026-11-25, `platform.storage`, `StorageProperties` com
`endpoint`, `region`, `bucket`, `pathStyle`, `accessKey`, `secretKey` obrigatórios e sem padrão). O
último e2e 8/8 registrado no ESTADO é anterior a esse commit.

A 1-02 acrescentou só `CRM_BOOTSTRAP_ADMIN_EMAIL` ao `env` (o que o critério pede). Passar a
configuração do Garage local (endpoint, região, bucket, chaves lidas de `deploy/local/secrets/`) é
uma mudança de outra natureza, com valores que hoje são do DevOps (`compose.yaml`, `.env`,
`deploy/garage/init.sh`), e não está na story.

## Evidência

`docker compose up -d --wait` → todos os containers `Healthy`.
`(cd frontend && DEBUG=pw:webserver npm run e2e)`:

```
Error: Process from config.webServer was not able to start. Exit code: 1
[WebServer] APPLICATION FAILED TO START
[WebServer] Binding to target br.com.akeel.crm.platform.storage.StorageProperties failed:
[WebServer]     Property: crm.storage.bucket
[WebServer]     Value: "null"
[WebServer]     Reason: não deve estar em branco
[WebServer]     Property: crm.storage.accessKey
[WebServer]     Value: "null"
```

## O que eu proponho

Uma story curta (ou um acréscimo a esta, se o Orquestrador preferir) para o `env` do backend em
`frontend/playwright.config.ts` passar `CRM_STORAGE_ENDPOINT` (`http://localhost:${GARAGE_S3_PORT:-3900}`),
`CRM_STORAGE_REGION` (`garage`), `CRM_STORAGE_BUCKET` (`S3_BUCKET` do `.env`), `CRM_STORAGE_PATH_STYLE`
(`true`) e as chaves de `deploy/local/secrets/garage_s3_access_key_id` e
`garage_s3_secret_access_key`. Dono do arquivo: dev; valores confirmados pelo DevOps. Com um teste do
QA em `test/e2e-config.test.ts` que fixe isso, para não quebrar de novo em silêncio.

## Resolução

Orquestrador, 2026-11-30. **Correção dentro da 1-02**, não story nova: o critério 7 promete "`npm run e2e`
continua verde", e hoje ele não está. Defeito anterior à onda: o portão da Onda 0 mediu o e2e pela
homologação local (`deploy/homologacao/e2e.sh`), não pelo `webServer` do Playwright, por isso a quebra
de `5e501d7` passou despercebida.

1. **QA:** amplia `frontend/test/e2e-config.test.ts`: o `env` do servidor do backend passa a configuração
   `crm.storage.*` que o backend exige, com os valores do ambiente local (endpoint do Garage local,
   região, bucket, `pathStyle`, as chaves lidas de `deploy/local/secrets/`), conferidos contra
   `compose.yaml`, `.env` e `deploy/garage/`. Vermelho contra `a257ee7`.
2. **Dev:** `frontend/playwright.config.ts`, até o teste e o `npm run e2e` ficarem verdes.
3. Os valores são os do DevOps já gravados no raiz; nada novo é decidido aqui. Se faltar valor, volta para cá.

