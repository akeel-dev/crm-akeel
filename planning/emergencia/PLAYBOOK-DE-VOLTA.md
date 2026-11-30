# Playbook de volta: do modo selvagem ao método normal

Adaptado do `brecho-apiTeam` (`planning/emergencia/PLAYBOOK-DE-VOLTA.md`, v2). Roda inteiro, na ordem,
quando o modo acaba (`REGRAS.md` §8). Quem conduz é o Orquestrador. Nenhum passo é pulado sem decisão
escrita do Pedro.

1. **Parar.** Nenhuma tarefa nova no modo. Tag `emergencia-fim` nos três repositórios; estado do `README.md` → **VOLTANDO**.
2. **Provar que o método ficou intacto.** `git diff emergencia-inicio..emergencia-fim -- TIME.md CLAUDE.md .claude/agents especificacao-crm-akeel-v1.1.md`
   vazio. ADR e `SISTEMA.md` só mudaram por commit do Arquiteto.
3. **Inventário.** `git log --grep='\[emergência\]' emergencia-inicio..emergencia-fim` nos três repositórios, cruzado com o
   `DIARIO.md`. Commit sem linha no diário, ou atalho sem linha na dívida, vira linha `S-nn` agora.
4. **Revisor do período inteiro**, em sessão limpa, por repositório: só o diff do período, a dívida e as histórias do diário.
   O que achar vira linha na dívida.
5. **Pagar a dívida pelo método normal**, na ordem que o Planejador propuser e o Pedro aprovar:
   "story a escrever" → Planejador; "teste escrito por quem implementou" e "mutação a medir" → QA, com a Emenda 1;
   "tela a reconciliar" → Dev de front contra a spec §8 e o design system; "ESTADO a reconstruir" → Orquestrador.
   Linha paga: **paga** com o commit. Linha adiada: **adiada** com a fala do Pedro.
6. **Portão** da onda em curso, com nenhuma linha `S-nn` **aberta**.
7. **Fechar e aprender.** Estado **ENCERRADO**; ⛳ nova na `FILA.md`; o que o modo ensinou vai ao `COLHEITA.md`.
   Nada desta pasta é apagado.
