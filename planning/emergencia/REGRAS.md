# Modo selvagem do CRM — as regras (ATIVO desde 2026-11-30)

Preparado pelo Orquestrador em 2026-11-30, a pedido do Pedro: *"precisamos acelerar nosso desenvolvimento
para entregar no dia 20 de janeiro"*. Adaptado do modo de emergência do `brecho-apiTeam`
(`Loja all/brecho-apiTeam/planning/emergencia/`, versão 2). **Ativado pelo "pode" do Pedro em 30/11**
(`planning/decisoes/2026-11-30.md §5`), com o escopo do §3 ("núcleo da virada") e o push como pendência
(§6 item 7, emendado na ativação). Nome: o Pedro chama o modo de **modo selvagem**; "selvagem" no sentido
estrito é a zona B (§5).

## 1. A conta que motiva

| | Dias úteis até 20/01/2027 | Observação |
|---|---|---|
| Calendário | ~35 (dez.: 22 sem o Natal; jan.: 13 sem o 1º) | 24/12 e 31/12 contam meio dia |
| Reserva para deploy na VPS, 2 ensaios de migração e virada | 5–7 | RF-MIG-04: dois ensaios completos |
| **Sobra para desenvolver** | **~28–30** | |

Ritmo no método normal: 2,5–4 stories por dia útil (`planning/roteiro.md`, estimativa de 30/11).

| Escopo | Stories | Dias no método normal | Cabe em 28–30? |
|---|---|---|---|
| Todos os módulos Must | ~90–100 | 25–40 | não, e P-01–P-06 travam 5 módulos de qualquer jeito |
| **Núcleo da virada** (§3) | ~50–55 | 14–22 | **sim, com folga pequena; com o modo, folga boa** |

**Conclusão:** o modo sozinho não leva todos os Must a 20/01. Ele leva o **núcleo da virada** com margem.
A data só fecha com **escopo fechado** (o brecho fez o mesmo: lista fechada, "abrir e conseguir vender").

## 2. O que o modo é, em uma frase

**Onde há risco (acesso, permissão, visibilidade, lixeira, migração, LGPD), nada muda; o modo "selvagem"
vale para telas e CRUD leve.** É a mesma divisão do brecho ("dinheiro segue o método inteiro"), usando a
lista que o projeto já tem: `rigor_completo_em` do `time.yml`.

| Zona | Módulos | O que vale |
|---|---|---|
| **A: rigor** | IAM, USR, TRS, MIG, API, LGPD (`rigor_completo_em`) | Método normal: QA antes, Dev, Revisor por story, Emenda 1. Só atalho de papelada (§4) |
| **B: selvagem** | PIP, DEA, ACT, BRD, CON, FLD, VIE, NOT, UI e todas as telas (trilha F) que não sejam de permissão | Atalhos do §5, com as travas do §6 |

## 3. O escopo: lista fechada (decidido pelo Pedro em 30/11: núcleo da virada)

**Entra no modo (núcleo da virada):**
1. O resto da Onda 1 (26 stories ativas: 1-04 a 1-29) — vender no quadro, negócios, atividades, lixeira.
2. 1-30 a 1-34 (permissões), **depois** da parte 3 da sessão 5 — zona A.
3. CON: pessoas e organizações (~5 stories) — zona B.
4. FLD: campos personalizados (~3–4) — zona B; a migração precisa deles.
5. IMP + MIG: importar do Pipedrive e os dois ensaios (~7–8) — zona A. **Depende da P-06** (acesso aos dados).
6. Deploy real na VPS (DevOps) — zona A.

**Fica para depois da virada** (o Pipedrive segue aberto só para isso, ou espera): LEA, PRD, PRP, BIL,
RPT, AUT, WPP, PRJ, API pública, VIE avançado (visões salvas, edição em massa), BRD lista/previsão/arquivo,
ACT lista/calendário, NOT além do essencial.

## 4. Atalhos da zona A (só papelada, como o brecho)

| Normal | No modo | Vai para a `DIVIDA.md` |
|---|---|---|
| Story completa do Planejador antes | **História curta** (5 a 10 linhas) no despacho, copiada no `DIARIO.md` — só para stories que ainda não existem (as da Onda 1 já existem e seguem como estão) | "story a escrever" |
| ⛳ detalhada na FILA a cada passo; `ESTADO.md` | **`planning/emergencia/DIARIO.md`** e o fecho do dia | "ESTADO a reconstruir" |

## 5. Atalhos da zona B (o selvagem)

| Normal | No modo | Vai para a `DIVIDA.md` |
|---|---|---|
| Planejador fatia antes | **História curta** do Orquestrador | "story a escrever" |
| QA e Dev separados | **Um agente só faz teste e código** (o teste por funcionalidade continua obrigatório) | "teste escrito por quem implementou" |
| Mutação/sabotagem (Emenda 1) | **Não roda** | "mutação a medir" |
| Revisor por story | **Um Revisor por lote** (lote = o que sobe junto, ~1 por semana), antes de subir | — |
| Tela segue §8 da spec e o design system | Tela nova pode nascer **só com os componentes que já existem**, sem desenho novo | "tela a reconciliar" |
| Até 2 stories em paralelo | **Até 3**, uma por repositório e uma de zona B no outro (a tabela de colisão continua valendo dentro de um repositório) | — |

## 6. As travas (valem nas duas zonas, sem exceção)

1. **Zona A segue o método inteiro.** Permissão, visibilidade, login, lixeira e migração não têm atalho.
2. **Banco e contrato nunca têm atalho.** Toda migração Flyway e toda mudança no `openapi.json` passam pelo
   Arquiteto. Migração só acrescenta.
3. **Nada sobe sem a suíte inteira verde** (`comandos.suite`) e o CI verde no GitHub.
4. **Código sem comentários** continua (§17).
5. **Atalho sem linha na `DIVIDA.md` é proibido.** Commit do modo leva `[emergência]` no título.
6. **Os documentos do método não mudam no modo:** `TIME.md`, `CLAUDE.md`, `.claude/agents/*`, ADRs,
   `SISTEMA.md`, a spec. Conferido em todo fecho de dia por `git diff emergencia-inicio`.
7. **Push diário.** ~~O modo não começa sem a permissão de escrita na `akeel-dev`.~~ → **30/11, na ativação:** o
   Pedro ligou o modo com o push pendente (a conta `PedrodeAndradecf` recebe 403). É a linha S-01 da
   `DIVIDA.md`. ~~Se não estiver resolvido até 2026-12-02, o modo para.~~ → **30/11:** raiz publicado; para
   backend e frontend o Pedro decidiu seguir sem push por enquanto, com `git bundle` diário no fecho do dia.

## 7. Fecho de cada dia e paradas

**Fecho:** uma linha por tarefa no `DIARIO.md`; `git log --since=midnight --grep='\[emergência\]'` bate com o
diário; cada atalho tem linha na dívida; tudo publicado; uma linha para o Pedro (o que subiu, o que falta,
o que depende dele amanhã).

**O modo para na hora se:** a suíte ou o CI ficarem vermelhos no `main`; um usuário vir o que não podia
(visibilidade); o fecho do dia não bater; um segredo aparecer; o prazo duro vencer. A causa é tratada no
método normal; religar pede "pode" novo.

## 8. Tempo e volta

- **Prazo duro:** 20/01/2027, com **revisão semanal** (toda segunda): o Orquestrador mostra stories feitas ×
  plano e a dívida acumulada; o Pedro renova o "pode" ou corta escopo. O brecho usou 7 dias; aqui são 7
  semanas, e dívida de 7 semanas sem revisão vira uma segunda obra.
- **Tags** `emergencia-inicio` e `emergencia-fim` no raiz, no backend e no frontend.
- **Volta:** o playbook do brecho, adaptado: provar que o método ficou intacto; inventário; Revisor do
  período inteiro em sessão limpa; pagar a dívida pelo método normal (QA reescreve "teste escrito por quem
  implementou", com mutação); portão. Começa logo depois da virada, antes dos módulos que ficaram de fora.

## 9. Pré-condições para ligar (conferidas na ativação, 30/11)

1. 1-03 fechada (`356277d`) ✅. Agente em voo: só o Arquiteto medindo PIT/Stryker num clone descartável,
   sem escrever nos repositórios — aceito.
2. Suíte verde no dia: backend 220/220 e frontend 279/279 (Revisor, `166f19e`/`2667539`) + 3/3 do teste do N1
   (`ab774c0`) ✅. Árvore limpa ✅. **Publicado: ❌** (S-01, prazo 02/12).
3. Escopo do §3 decidido ✅. A parte 3 da sessão 5 segue com o Pedro: trava só 1-30 a 1-34.
4. P-06 e P-07 com a Akeel: pendentes — travam o item 5 do §3 (migração), não o resto.
