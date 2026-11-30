# FILA — crm-akeel

Dono: Orquestrador. Diz **qual é a próxima ação e de quem ela é**. Limite:
`limites.fila_linhas` do `time.yml`; no portão, as seções velhas vão para
`planning/arquivo/`.

Como saber que esta FILA está velha: a data da ⛳ mais nova é anterior ao último
commit de outro papel. Nesse caso, o artefato datado vence.

---

## 2026-11-30 (noite) — ⛳ LEIA ESTA SEÇÃO PRIMEIRO — 🔥 MODO SELVAGEM ATIVO

**O modo selvagem está ligado** (decisões 30/11 §5). Antes de despachar, leia `planning/emergencia/README.md`
e `REGRAS.md`. Enquanto ele durar, o cursor do dia a dia é `planning/emergencia/DIARIO.md`; esta seção só
muda na ativação, nas revisões de segunda e no fim.

- **Prazo duro:** 20/01/2027 (virada do núcleo). **Revisão:** toda segunda; a primeira é 07/12.
- **Escopo:** resto da Onda 1, 1-30–1-34 (após a sessão 5), CON, FLD, IMP/MIG, deploy.
- **Zona A** (método normal): IAM, USR, TRS, MIG, API, LGPD. **Zona B** (selvagem): o resto do escopo.
- **Onda 1:** 1-01, 1-02, 1-03 ✅. **Rodada 3 parada no fim de 30/11 (pedido do Pedro):**
  - **1-04** DevOps entregue (raiz `175152e`): critérios 2–6 ✅; critério 1 com e2e 3 vermelhos (nome do 1º admin)
    → `conflitos/devops-1-04-nome-do-primeiro-administrador-no-e2e.md`. Falta: decisão do conflito, Revisor.
  - **1-05** QA vermelho (backend `39aa1d8`, só no ramo `1-05-vermelho` do `pessoal`): **o `main` do backend não
    compila os testes até o Dev** → `conflitos/qa-1-05-esqueleto-fora-do-caminho-do-qa.md`. Próximo: despachar o Dev
    (cria `access.Viewer`, `access.Permissions`, exceções de `platform.web`, faz o verde), depois QA refaz o ritual, Revisor.
  - Medição PIT/Stryker: `planning/arquivo/onda-1/mutacao-medicao/README.md`.

### Para mostrar ao humano
- **Push:** raiz → `origin` (`akeel-dev`); backend e frontend → remoto `pessoal` (repos privados do Pedro) até a
  transferência para a `akeel-dev`. Revogar os tokens colados na conversa (26/11 e 30/11) quando trocarmos.
- **Mutação por ferramenta (decidir):** recomendo adotar PIT na zona A por story (classes alteradas, testes do
  módulo, `timeoutConstant=180000`, ~10–12 min) e Stryker `--incremental`; aceitar o ADR 0006 proposto e gravar
  `comandos.mutacao_*` no `time.yml` (é seu). Até lá, ritual manual.
- **Parte 3 da sessão 5:** trava 1-30–1-34. **P-06 e P-07** com a Akeel: travam a migração.
- **Revogar o token do GitHub** exposto na sessão de 26/11.

---

## 2026-11-30 — seção anterior (substituída pela de 30/11, noite)

**Onde paramos:** Onda 1 em execução. **Rodada 1 fechada** (1-01 e 1-02). **Rodada 2 em voo:** 1-03, Arquiteto,
QA e Dev feitos e suíte completa verde no `main` (`ac8fbfe`); **o Revisor está revisando** (despachado em 30/11, retomada).
Decisões do Pedro de 30/11 em `planning/decisoes/2026-11-30.md`: §1, primeira rodada e hipóteses Q1–Q10 e
Q13 aceitas; §3, **ADR 0005 aceito com D1–D10**.

**Medição (30/11, macOS):** frontend em `6f238cb`, `npm test` 279/279 em 5 rodadas seguidas, `cmp` ok;
num clone só do frontend, 275 passam e 4 são pulados; e2e 8/8. O backend não foi medido hoje (`46e767a`, sem mudança).

**Achado de processo:** o `npm run e2e` estava quebrado desde `5e501d7` (25/11), e o portão da Onda 0 não
viu, porque mediu o e2e pela homologação. Resolvido na 1-02 (`conflitos/dev-1-02-e2e-storage.md`). Vai
para a COLHEITA: o portão mede o e2e pelos dois caminhos.

### Stories

| Story | Estado | Commits | Revisão |
|---|---|---|---|
| 1-01 | ✅ fechada; ADR 0005 aceito | raiz `080b64a`, `dd7238f`, `35cdba8` | `reviews/1-01.md`: passa com ressalvas; N3 e N6 resolvidos pelo Planejador em `16bf871` |
| 1-02 | ✅ fechada | frontend `e478e95`, `a257ee7`, `e4a55a7`, `10dbd0b`, `69c3a87`, `eabd04e`, `6f238cb` | `reviews/1-02.md`: não passou (B1), reconferida e passa com ressalvas (`f9e6038`) |
| 1-03 | ✅ fechada (passa com ressalvas; N1 pago em backend `ab774c0`; Registro preenchido) | backend `8cdc538`, `de797ce`, `5f39770`, `166f19e`; frontend `9655fe1`, `2667539`; raiz `bec008d`, `35db77f`, `9c04cde`, `a2ba5d1`, `ac8fbfe` | `reviews/1-03.md`: não passou (B1); reconferida, **passa com ressalvas** (B1 fechado); N1–N7 em `DIVIDA.md` |

### Para mostrar ao humano

**Decisões pendentes com o Pedro (com recomendação):**
- **Parte 3 da sessão 5** (C1–C12, B-012–B-014, P-19): trava as stories 1-30 a 1-34. Recomendações em
  `planning/decisoes/2026-11-26-roteiro-sessao-5.md`.
- **Funil padrão por pessoa (Q-005; pergunta 1 do Planejador):** nenhuma story grava o "último funil
  aberto", e o critério 6 da 1-27 depende disso. Recomendo: a 1-20 passa a gravá-lo em `user_preference`.
  Não trava nada antes da 1-14.
- As 6 perguntas de produto do ADR 0005 seguem com hipótese (ver `planning/ondas/onda-1.md`, "ADR 0005 na onda").

**Só o Pedro pode fazer:** iguais às da seção de 26/11 abaixo; mais o **Write na `akeel-dev`** para o push
(os commits do raiz e do frontend desde 26/11 estão só locais). O e-mail do admin da sandbox é de baixa
prioridade (decisoes 30/11 §2).

### Próxima ação de cada papel

| Papel | Próxima ação | Bloqueada por |
|---|---|---|
| arquiteto | medir PIT e Stryker (Emenda 1, item 3) (em voo) | — |
| devops | 1-04 | 1-03 |
| orquestrador | `/colher` (o achado do e2e) | — |

### Notas da Onda 1 (não bloqueantes)

- `reviews/1-03.md` N1 (ramo 401 de `SessionController.session` sem teste; sabotagem SJ sobreviveu), N2–N4, N6, N7;
  N5 (`SISTEMA.md` e `docs/arquitetura/modulos.md` desatualizados) é do Arquiteto.
- `reviews/1-02.md` N2–N5: o indicador de carregamento de rota sem teste; escrita que falha por rede sem aviso;
  barramento próprio de ouvintes; `CRM_STORAGE_*` literais no `playwright.config.ts`.
- As sabotagens vêm no relatório de cada papel; o Orquestrador as grava em `planning/arquivo/<id>-sabotagens.md`
  (pergunta 3 do Planejador; mesmo caminho da Onda 0, `d7cfb90`).
- Pergunta 2 do Planejador (onde ficam as funções puras da 1-13): o Arquiteto responde no despacho da 1-03.

---

## 2026-11-26 (15:10) — seção anterior (substituída pela de 30/11)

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
