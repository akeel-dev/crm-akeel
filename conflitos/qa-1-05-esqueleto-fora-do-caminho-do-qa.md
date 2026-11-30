# Conflito — qa: o esqueleto da Emenda 1 item 2 fica fora do caminho do QA

Aberto por: qa. Data: 2026-11-30. Story: 1-05. Estado: aberto

## O que está em conflito

A Emenda 1 item 2 (`TIME.md`) diz que, quando o vermelho viria de classe inexistente, "o QA cria o
esqueleto mínimo que deixe o teste chegar à asserção". O `time.yml` (`escrita.qa`) dá ao QA só
`backend/src/test/**`, `frontend/test/**` e `frontend/e2e/**`. Na 1-05 a regra mora em tipos que não
existem (`Viewer`, a checagem em `access`, as exceções de `platform.web`), e o esqueleto teria de ir
para `backend/src/main/**`, que é do Dev. O despacho manteve "só seus caminhos".

Consequência: no `main` do backend, os testes da 1-05 (commit do QA) **não compilam** até o Dev criar
os tipos. A falha de compilação está isolada num arquivo de teste
(`backend/src/test/java/br/com/akeel/crm/support/ProbeUseCases.java`, o caso de uso de teste), mas como
o `test-compile` é do módulo inteiro, **`./mvnw verify` e qualquer `teste_unico` do backend ficam
vermelhos por compilação até o commit do Dev**. A imagem da homologação não é afetada
(`backend/Dockerfile` usa `-Dmaven.test.skip=true`).

## Evidência

2026-11-30, máquina do Pedro (macOS, JDK 25.0.5.1, Docker ligado):

```
(cd backend && ./mvnw -B test -Dtest=ProblemDetailsInTheContractTest -Dsurefire.failIfNoSpecifiedTests=false)
[ERROR] COMPILATION ERROR :
[ERROR] .../support/ProbeUseCases.java:[3,31] cannot find symbol
...
```

O vermelho pela regra foi medido numa cópia descartável do backend no scratchpad, com um esqueleto
permissivo (os tipos existem, a checagem deixa tudo passar, sem tratador de erro): 36 testes,
24 falhas de asserção, 0 erros. Saída no relatório do QA.

## O que eu proponho

Uma de duas, à escolha do humano (dono de `TIME.md` e `time.yml`):

1. **Emendar o item 2**: "o esqueleto mínimo vai num commit do Dev, antes do commit do QA, só com as
   assinaturas que o QA listar; o QA mede o vermelho sobre ele". Mantém o `escrita` como está.
2. **Dar ao QA, só para o esqueleto, `backend/src/main/**`** com a regra "assinaturas sem lógica,
   revistas pelo Revisor". Mais rápido, mas mistura os caminhos.

Até lá, o QA mede o vermelho numa cópia descartável e entrega ao Dev a lista de assinaturas (feito
na 1-05).

## Resolução

