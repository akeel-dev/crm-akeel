# Diário do modo selvagem

Uma linha por tarefa ou acontecimento: **data hora · papel · zona · história curta · commits · subiu?**
Fecho de cada dia: `REGRAS.md` §7.

| Data/hora | Papel | Zona | História curta | Commits | Subiu? |
|---|---|---|---|---|---|
| 30/11 | Orquestrador | — | **Ativação.** "Pode" do Pedro ("sim, vamos para o modo selvagem"); escopo = núcleo da virada; push pendente (S-01, prazo 02/12). Base: 1-03 fechada, backend 220/220 + 3/3 (N1), frontend 279/279. Arquiteto medindo PIT/Stryker num clone (Emenda 1). | raiz: este commit; tags `emergencia-inicio` (locais) | não (sem push) |
| 30/11 17:25 | Orquestrador | — | **S-01 parcial.** Raiz publicado (`cdc4826..d099cbf`, tag `emergencia-inicio`). Backend e frontend: "Repository not found" para `PedrodeAndradecf`; o Pedro decide seguir assim. Bundles verificados em `~/crm-akeel-bundles/` (backend e frontend, 30/11). | raiz `d099cbf` | — |
| 30/11 17:50 | Orquestrador | — | **S-01 paga (espelho).** Criados `PedrodeAndradecf/crm-akeel-backend` e `-frontend`, privados; remoto `pessoal` com credencial no Keychain só para esses caminhos (`credential.useHttpPath`); publicados `main` e `emergencia-inicio` (backend `ab774c0`, frontend `2667539`). Push diário: raiz → `origin`, produto → `pessoal`. | — | — |
| 30/11 19:00 | Arquiteto | — | **Medição PIT/Stryker entregue** (Emenda 1 item 3). PIT viável só com `timeoutConstant=180000` (~10–12 min por 4 classes; 160 s por 1); Stryker incremental 16–20 s. ADR 0006 proposto, fora de `docs/adr/` (trava 6). Arquivado em `planning/arquivo/onda-1/mutacao-medicao/`. Decisão de adoção com o Pedro. | raiz: este commit | sim |
