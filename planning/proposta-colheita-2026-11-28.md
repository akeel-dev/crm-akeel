# Proposta de colheita para o kit — 2026-11-28

Do Orquestrador do `crm-akeel` para o Pedro. **O Orquestrador não escreve no kit**
(`/Users/pedro/Desktop/time-padrao/COLHEITA.md`): você decide e escreve.

Base: entradas 12 a 18 do `COLHEITA.md` deste projeto (colheita da Onda 0 e da sessão de estudo 5).

---

## 1. Promoções (segundo contexto de um candidato do kit)

### Kit C9 → regra · projeto nº 14

**Forma genérica:** pendência, decisão ou regra do humano escrita no artefato de retomada atravessa a
sessão; dita só na conversa, some na retomada fria. Trabalho **fora de onda** (estudo, decisão, regra nova)
também reescreve o marcador de retomada no fim da sessão, e regra de segurança vai para lá na hora.

| Contexto | Evidência |
|---|---|
| 1º (kit, B-10, brecho) | ver `COLHEITA.md` do brecho, B-10 |
| 2º (este projeto, nº 14) | em 26/11 a sessão de estudo andou, mas a ⛳ ficou a de 25/11; a retomada de 27/11 trouxe o retrato velho e o humano precisou colar a conversa para recuperar quatro pontos, entre eles uma regra de segurança da produção. Conserto: ⛳ de 26/11, raiz `2986963` |

**Onde o método pode aplicar:** `/retomar` compara a data da ⛳ com o último artefato datado e avisa
quando a ⛳ é mais velha; o fechamento de qualquer sessão reescreve a ⛳.

### Kit C19 → regra · projeto nº 15

**Forma genérica:** o que a leitura da documentação não decide, uma sonda descartável mede. Antes de
decidir o que um componente externo "faz", medir num clone descartável.

| Contexto | Evidência |
|---|---|
| 1º (kit, B-47, brecho) | ver `COLHEITA.md` do brecho, B-47 |
| 2º (este projeto, nº 15) | critério de CORS da 0-13 parecia impossível pela leitura; o QA subiu o componente num clone com implementação descartável e mediu o comportamento real, que virou a leitura aceita (`conflitos/qa-0-13-cors.md`) |

---

## 2. Candidatos novos (um contexto)

### Projeto nº 13 → candidato

**Forma genérica:** com escrita separada por papel, o manifesto de dependências é de um papel só, mas
quase toda story de outro papel pode precisar dele. Se o fatiamento não pergunta, por story, "isto muda o
manifesto?", o papel trava no meio da execução.
**Evidência:** duas stories da mesma onda (`conflitos/0-06-dependencias-pom.md`,
`conflitos/devops-0-07-pom.md`). Duas ocorrências num projeto ainda são um contexto.
**Relação:** vizinho do kit C4 (custo estrutural da escrita separada), mas com outra forma: lá documento e
código descolam; aqui um papel fica sem o arquivo de que precisa.

### Projeto nº 16 → candidato

**Forma genérica:** antes de qualquer teste num sistema de produção de terceiros, inventariar só lendo o
que dispara sozinho (webhooks, automações, filas) e o que custa (licenças). Só com esse inventário se
decide se o teste pode ser isolado.
**Evidência:** `planning/decisoes/2026-11-26-roteiro-sessao-5.md`, partes 1 e 2 (o teste foi dispensado
porque todo registro novo disparava integrações externas).

---

## 3. Pacotes de stack (a stack Java + Spring + Postgres + Testcontainers se repete)

O kit já tem o pacote 4 (desta stack) e o 5 (macOS). Proposta de acréscimos:

| Pacote | Sintoma | Como reconhecer | Origem no projeto |
|---|---|---|---|
| 4 | Spring Boot 4.2: `server.request.header.forwarded.strategy=native` não existe mais (use `web-server`) | `No enum constant …ForwardedHeaderStrategy.native` na subida | nº 6 |
| 4 | db-scheduler sem `scheduler-name` faz lookup de hostname em cada contexto (5 s no macOS) | "Hostname-lookup took 5037ms" no log; suíte muito mais lenta | nº 10 |
| 5 | O Mac dorme durante a suíte longa e testes sensíveis a tempo estouram | timeout sem falha de asserção; `pmset -g log` mostra "Idle Sleep" no intervalo; rodar com `caffeinate -i` | nº 12 |

**Fica só no projeto** (não é desta stack nem do macOS em geral): nº 7 (openapi-typescript e cookie),
nº 8 (Keycloak 26), nº 9 (rclone crypt), nº 17 (Garage v2.5.0), nº 18 (credencial do GitHub). Se um
próximo projeto repetir Keycloak ou Garage, eles viram pacote.
