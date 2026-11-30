# 1-04 — sabotagens do DevOps (2026-11-30)

Transcrito pelo Orquestrador do relatório do DevOps (commit raiz `175152e`). Quem mediu foi sempre o
`deploy/homologacao/verificar.sh` (ou `deploy/local/verificar.sh`) real, em cópia de `deploy/` ou ao vivo
pela Admin API/SQL, depois revertido; ambiente recriado do zero no fim (deploy 22:24:48Z, tudo `ok`).

| Id | Sabotagem | Resultado |
|---|---|---|
| S1 | sem CSP | `FALHOU [cabecalhos] GET /: content-security-policy aparece 0 vezes (esperado 1)` |
| S2 | sem `frame-ancestors` | CSP fora do esperado |
| S3 | sem `default-src 'self'` | CSP fora do esperado |
| S4 | com `unsafe-eval` | CSP fora do esperado |
| S5 | `unsafe-inline` em `script-src` | CSP fora do esperado |
| C1 | controle: `unsafe-inline` só em `style-src` | exit 0 |
| S6–S8 | sem HSTS / nosniff / Referrer-Policy | "aparece 0 vezes" em cada |
| S9 | sem `proxy_hide_header X-Content-Type-Options` | `x-content-type-options aparece 2 vezes` |
| S10 | `add_header` dentro de `location /` | cabeçalhos do `server` somem; CSP 0 vezes |
| S11 | api sem o segredo | `KEYCLOAK_ADMIN_CLIENT_SECRET nao chegou como arquivo de segredo, ou esta no ambiente` |
| S12 | segredo também no ambiente | a mesma falha |
| S13 | segredo trocado | `o segredo em /run/secrets/... nao e o de ./local/secrets/crm_api_client_secret` |
| S14 | sem client id | `KEYCLOAK_ADMIN_CLIENT_ID '', esperado 'crm-api'` |
| S15 | outro primeiro administrador | `FALHOU [admin] ... esperado 'ana…'` |
| S16 | `crm-api` com `realm-admin` | `FALHOU [segredo] ... papeis efetivos ... realm-admin` |
| S17 | `offline_access` direto na conta | `papeis alem do realm-management: offline_access` |
| S18 | diego com parênteses no nome | vermelho (checagem antiga, `COLHEITA` 8) |
| S19 | diego não verificado | vermelho |
| S20 | diego como primeiro administrador | `FALHOU [3] diego.semacesso@akeel.com.br é o primeiro administrador` |
| S21 | diego ausente | `usuário … ausente` |
| C3 | controle local | exit 0 |

Tropeços: 1ª rodada inválida (`comum.sh` achava a raiz pelo diretório corrente; driver corrigido e
repetido); S11–S15 refeitas com o proxy restaurado da S10; token do master expirou na S17 (limpo).
