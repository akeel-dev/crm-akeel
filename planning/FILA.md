# FILA — crm-akeel

Dono: Orquestrador. Diz **qual é a próxima ação e de quem ela é**. Limite:
`limites.fila_linhas` do `time.yml`; no portão, as seções velhas vão para
`planning/arquivo/`.

Como saber que esta FILA está velha: a data da ⛳ mais nova é anterior ao último
commit de outro papel. Nesse caso, o artefato datado vence.

---

## 2026-11-26 (15:10) — ⛳ LEIA ESTA SEÇÃO PRIMEIRO

**Onde paramos:** Onda 0 fechada (25/11). Em 26/11 andou a **sessão de estudo 5** (permissões):
sandbox validada, e a **parte 1 (inventário da produção) feita** pelo Orquestrador via Claude in Chrome,
só leitura. Resultado em `planning/decisoes/2026-11-26-roteiro-sessao-5.md`, parte 1. Parte 2 dispensada.
Nenhum agente rodando.

**⚠ Regra do Pedro para o Pipedrive de produção (26/11):** a conta é Ultimate e roda os processos da
Akeel hoje. **Nada pode alterar a produção nem o fluxo que já existe.** Só leitura; nunca Salvar, nunca
abrir formulário de criação ou tela de edição sem o Pedro. Qualquer negócio ou pessoa criado dispara 2
webhooks do n8n e automações (21 ativas). O Chrome conectado é o perfil da Akeel, já logado.

**Achado da parte 1:** os 6 usuários são Administrador, num grupo só, sem conjuntos personalizados. A
Akeel hoje não usa restrição nenhuma; o nosso modelo será mais restritivo (treinamento). A P-19 vira
"em qual perfil entra cada um dos 6".

### Para mostrar ao humano

**Decisões pendentes com o Pedro (com recomendação):**
- **Começar a Onda 1?** Recomendo: sim, pelo núcleo de vendas na ordem do roteiro; o Planejador fatia
  (os ✅ primeiro). O USR espera a parte 3 abaixo.
- **Parte 3 da sessão 5:** C1–C12, B-012–B-014 e P-19 (com o perfil de cada um dos 6). Recomendações
  no roteiro da sessão 5.

**Só o Pedro pode fazer:**
- sessão de estudo 1 (contatos e campos) e as demais da spec §14.2;
- corrigir o e-mail do admin da sandbox de `.com.vr` para `.com.br`;
- com a Akeel: P-07 (prazo), P-01–P-06, P-17 (backup no Brasil); avisar sobre o limite de automações
  e a falha alta do fluxo do n8n que coleta pessoas (achados da parte 1);
- liberar o deploy real quando quiser (§24; condições em §29);
- antes da produção: trocar os secrets do Keycloak e revogar o token antigo do GitHub.

### Próxima ação de cada papel

| Papel | Próxima ação | Bloqueada por |
|---|---|---|
| planejador | fatiar a **Onda 1** (núcleo de vendas) | o "sim" do Pedro |
| orquestrador | levar a sessão 5 para a spec (§5.4, §5.5, §9.1, Apêndice B, P-19; fechar Q-006 e Q-009) | a parte 3 |
| orquestrador | `/colher` | o "sim" do Pedro |
| demais | — | Onda 1 fatiada |

### Notas que a Onda 1 precisa herdar

Iguais às da seção de 25/11 abaixo.

### Em voo

- **Onda 1 fatiada** em 28/11 (`planning/ondas/onda-1.md`, stories 1-01 a 1-34): 29 ativas e 5 rascunhos
  bloqueados pela parte 3 da sessão 5 (1-30 a 1-34). Antes de despachar: aceite do ADR 0005 (1-01, Q11) e
  as perguntas Q1–Q13 da onda, todas com hipótese. Primeira rodada possível: 1-01 (Arquiteto) com 1-02 (front).
- **Commits do raiz só locais desde 26/11** (push recusado: a conta `PedrodeAndradecf` tem só leitura na
  `akeel-dev`; o token está certo). O Pedro decidiu em 28/11 manter local até um admin da organização dar
  Write nos 3 repositórios. Ao destravar: `git push` no raiz (e nos produtos, se tiverem commits).

---

## 2026-11-25 (17:40) — seção anterior (substituída pela de 26/11)

**Onde paramos:** **a Onda 0 (fundação) fechou** no portão de 25/11 (ver "Fechamento" em
`planning/ondas/onda-0.md`). As seções antigas desta fila estão em `planning/arquivo/FILA-onda-0.md`.
Nenhum agente rodando. Tudo commitado e publicado nos três repositórios.

**Última medição (portão, 25/11 17:30, macOS):** `comandos.suite` exit 0 (backend 177/177 em `46e767a`,
frontend 239/239 em `63752e9`), arquitetura 16/0, e2e 8/8 na homologação local.

### Para mostrar ao humano

**Decisão pendente com o Pedro (com recomendação):**
- **Começar a Onda 1?** Recomendo: sim, pelo núcleo de vendas na ordem do roteiro (IAM → USR, PIP → DEA →
  ACT, BRD, TRS). O primeiro passo é o Planejador fatiar a Onda 1 a partir da spec (os módulos ✅ primeiro).
  **USR (permissões) depende da sessão de estudo 5 do Pipedrive e do mapeamento da P-19** — ver abaixo.

**Só o Pedro pode fazer (não bloqueia o fatiamento):**
- sessões de estudo do Pipedrive (spec §14.2) — a **5 (permissões)** e a **1 (contatos e campos)** primeiro;
  **roteiro da 5 pronto:** `planning/decisoes/2026-11-26-roteiro-sessao-5.md` (inclui a decisão da P-19);
- P-19: mapear os conjuntos de permissões nos 4 perfis do Keycloak;
- com a Akeel: P-07 (prazo), P-01–P-06, provedor do backup no Brasil (P-17);
- liberar o deploy real quando quiser (§24; condições em §29);
- antes da produção: trocar os secrets do Keycloak e revogar o token antigo do GitHub.

### Próxima ação de cada papel

| Papel | Próxima ação | Bloqueada por |
|---|---|---|
| planejador | fatiar a **Onda 1** (núcleo de vendas) | o "sim" do Pedro |
| orquestrador | `/colher` (consolidar lições novas na `COLHEITA.md`) | o "sim" do Pedro |
| demais | — | Onda 1 fatiada |

### Notas que a Onda 1 precisa herdar

- Expor `platform.events` e `platform.mail` com `@NamedInterface` na primeira story que os usar (`decisoes §31`).
- Dinheiro em payload de evento: teste de `BigDecimal` (`reviews/0-12.md` N8).
- Tela de erro geral e sessão relida (`decisoes §30`, item 4).
- Rodar a suíte do backend com `caffeinate -i`; nunca duas suítes do backend juntas (`COLHEITA.md`).

### Em voo

Nada.
