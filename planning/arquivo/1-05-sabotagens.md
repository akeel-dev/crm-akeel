# 1-05 — vermelho e sabotagens do QA (2026-11-30)

Transcrito pelo Orquestrador do relatório do QA (backend `39aa1d8`). Logs em `planning/arquivo/onda-1/1-05-qa-logs/`.

**Atenção:** no `main` do backend os testes não compilam até o Dev criar `access.Viewer`, `access.Permissions`
e as exceções de `platform.web` (erro só em `support/ProbeUseCases.java`). Conflito:
`conflitos/qa-1-05-esqueleto-fora-do-caminho-do-qa.md`.

**Vermelho** (cópia descartável, esqueleto permissivo): `Tests run: 36, Failures: 24, Errors: 0` (`red-skel.log`).
**Verde** contra implementação de referência descartável (não commitada): 36/36 (`green-ref2.log`, `green-restored.log`).

| Sabotagem | Classe | Resultado |
|---|---|---|
| S1 escopo invertido (`_own` ↔ `_team`) | OwnershipScopeCheckTest | 4 falhas de 10 |
| S2 ignora `is_admin` | AdministratorPermissionTest | 2 de 4 |
| S3a chave fora do catálogo por prefixo | PermissionCatalogTest | 2 de 6 |
| S3b chave fora do catálogo sem caixa | PermissionCatalogTest | 1 de 6 |
| S4 `_team` aceita grupo pai | OwnershipScopeCheckTest | 2 de 10 |
| S5 `INACTIVE` passa | InactiveUserIsRefusedOnEveryRequestTest | 3 de 4 |
| S6 500 devolve a mensagem da exceção | ErrorResponseFormatTest | 1 de 6 |
| S7 422 com nome Java do campo | ErrorResponseFormatTest | 1 de 6 |
| S8 `application/json` no lugar de `problem+json` | ErrorResponseFormatTest | 4 falhas |

**Pendente:** refazer o ritual sobre o código real do Dev (novo despacho do QA após o verde).
