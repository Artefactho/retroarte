# RetroArte (por Artefactho)

Sistema unificado de emulação retrô **1-Clique** desenvolvido pela **Artefactho**.

> **Nota de Arquitetura:** Este repositório versiona exclusivamente o **motor leve, launcher C#, scripts de atualização, guias visuais e perfis técnicos** do `RetroArte`. **Nenhuma ROM, ISO ou BIOS comercial é hospedada neste repositório.**

---

## Edições Compatíveis com Este Canal Único
Todas as distribuições utilizam exatamente o mesmo núcleo `RetroArte`, diferenciando-se apenas pelo catálogo de consoles em `roms/`:
- **RetroArte Completo** (`16` consoles / `4.522` jogos — driver `vulkan`)
- **RetroArte — SNES Edition (1-Clique)** (`776` jogos — driver `d3d11` universal)
- **RetroArte — Mega Drive Edition (1-Clique)** (`771` jogos — driver `d3d11` universal)

## Como Funciona a Atualização Segura (`ATUALIZAR_SISTEMA.bat`)
1. Consulta a última Release oficial em `Artefactho/retroarte`.
2. Cria backup automático de `saves/` e `es_settings.cfg` em `backup_pre_update/`.
3. Aplica apenas os arquivos novos do motor sem sobrescrever `roms/`, `saves/`, `bios/` ou `es_settings.cfg` do usuário.
