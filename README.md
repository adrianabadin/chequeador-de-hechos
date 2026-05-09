# chequeador-de-hechos

Full product repository for a globally installable fact-checking skill powered by NotebookLM MCP.

## What this repository contains

- `fact-checking-notebooklm/` installable skill directory
- PowerShell helpers for dependency checks and repository validation
- examples and eval prompts
- GitHub Actions validation and packaging workflows

## Core behavior

The skill:

1. starts with a visible brainstorming phase
2. splits text into atomic claims
3. prefers NotebookLM notebook evidence first
4. activates mandatory Argentine sources for political/news claims when notebook evidence is incomplete
5. returns `[REAL]`, `[FALSO]`, or `[NO COMPROBABLE]`
6. offers an optional final critique

## Required dependency

This repository targets the exact package `notebooklm-mcp-cli`.

If it is missing, use:

- `uv tool install notebooklm-mcp-cli`
- or `pipx install notebooklm-mcp-cli`
- or `pip install --user notebooklm-mcp-cli`

## Mandatory Argentine sources for sensitive topics

- Chequeado
- Infobae
- Clarin
- La Nacion
- Ambito Financiero

These sources are enforced only for political or news claims when notebook-first evidence is not enough.

## Install skill locally

Copy or install the `fact-checking-notebooklm/` directory into your global skills directory.

## Validate repository

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/install_notebooklm_mcp.tests.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/skill_content.tests.ps1"
```

## Critique behavior

The skill always offers an optional final critique but does not emit it automatically.