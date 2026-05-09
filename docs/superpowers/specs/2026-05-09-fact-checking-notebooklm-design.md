---
title: Fact-Checking NotebookLM Skill Design
date: 2026-05-09
status: draft-approved
topic: fact-checking-notebooklm
---

# Fact-Checking NotebookLM Skill Design

## Goal

Create a globally installable skill repository that automates fact-checking workflows for input text, prioritizes NotebookLM MCP research, and enforces mandatory source restrictions for sensitive political or news-related claims. Final deliverable must be suitable for publishing to the existing GitHub repository at `https://github.com/adrianabadin/chequeador-de-hechos`.

The repository should be a full product, not only a single `SKILL.md` file. It should include packaging support, examples, validation scripts, evaluation prompts, and CI workflows.

## Constraints And Explicit User Requirements

- Communication during build process stays in caveman mode.
- If the user later requests the optional final critique, caveman mode is disabled for that critique output.
- The skill itself must be bilingual (`ES/EN`) for better triggering across prompts.
- The skill must always start with a brainstorming phase before fact-checking action.
- The skill must verify whether the exact MCP package `notebooklm-mcp-cli` is installed.
- If MCP is missing, the skill must install that exact package, not a substitute.
- The skill must prefer existing NotebookLM notebooks before external validation.
- For political or news claims requiring external validation, the skill must force use of the following mandatory sources:
  - `Chequeado`
  - `Infobae`
  - `Clarin`
  - `La Nacion`
  - `Ambito Financiero`
- The skill must offer a final technical critique, but must not emit it automatically.
- Work must be pushed to the existing GitHub repository, not a new repository.

## Observed Environment

- Local repository exists with remote `origin` set to `https://github.com/adrianabadin/chequeador-de-hechos`.
- Repository currently has no commits.
- `notebooklm-mcp-cli` is installed in Python site-packages at version `0.6.5`.
- `notebooklm-mcp` package is not installed.
- NotebookLM MCP server responds successfully through available MCP tooling.
- `gh` was not visible in earlier shell checks, so implementation should not depend on `gh` being available in PATH for core git push workflow.

## Product Scope

This repository will contain:

- Installable skill folder with production-ready `SKILL.md`
- Supporting references and templates
- Helper PowerShell scripts for dependency verification and validation
- Example inputs and expected behavior notes
- Evaluation prompts for manual or future automated validation
- GitHub Actions workflows for repository validation and packaging
- README documentation for installation, usage, limits, and examples

## Recommended Architecture

Use a full product layout centered on one installable skill directory plus supporting repository assets.

```text
README.md
fact-checking-notebooklm/
  SKILL.md
  examples/
    political-news-input.md
    expected-behavior.md
  references/
    research-prompt-template.md
    output-template.md
    source-policy.md
  scripts/
    check_notebooklm_mcp.ps1
    install_notebooklm_mcp.ps1
    validate_skill_repo.ps1
evals/
  evals.json
.github/
  workflows/
    ci.yml
    package.yml
```

## Skill Behavior Design

### 1. Brainstorm Phase

The skill always starts with an explicit brainstorming stage. It must not ask for private chain-of-thought. Instead, it produces a visible `Brainstorm Summary` with:

- probable utility of the text
- gray areas or ambiguity
- likely bias or framing risks
- high-impact factual claims
- reasons those claims deserve priority validation

This satisfies the requirement to reason before acting without requiring hidden reasoning disclosure.

### 2. Dependency Verification

The skill checks whether `notebooklm-mcp-cli` is available. It should not assume a single package manager. Installation attempts should use a fallback order:

1. `uv tool install notebooklm-mcp-cli`
2. `pipx install notebooklm-mcp-cli`
3. `pip install --user notebooklm-mcp-cli`

After installation attempt, the skill must re-check availability. If unavailable, the skill stops with a clear error and manual remediation guidance.

The repository scripts should support this logic, while `SKILL.md` explains how to execute it.

### 3. Claim Decomposition

The skill splits input text into atomic factual claims.

Rules:

- keep claims small and independently verifiable
- exclude pure opinions and rhetorical flourishes
- preserve quoted factual assertions if they are presented as reportable facts
- mark ambiguous claims conservatively

### 4. Topic Classification

The skill classifies content as one of:

- `politics`
- `news`
- `general`
- `mixed`

If any high-impact claim falls into politics or news, the skill activates sensitive-source restrictions for external validation.

### 5. Notebook-First Research

Research order is strict:

1. inspect available notebooks
2. query relevant notebooks first
3. only escalate to external-source-oriented research if notebooks do not provide enough evidence

This keeps user-owned knowledge base as primary evidence layer.

### 6. Restricted Research Prompt

If a political or news claim needs external validation, the skill must generate a NotebookLM research prompt that explicitly demands strict comparison against the mandatory Argentine media set:

- `Chequeado`
- `Infobae`
- `Clarin`
- `La Nacion`
- `Ambito Financiero`

The prompt should instruct the agent to:

- search for direct evidence relevant to each claim
- identify conflicts between sources
- distinguish reporting from opinion pieces when possible
- cite exact outlet and article-level evidence when available
- avoid inventing missing confirmations

### 7. Verdict Output

Per claim, the skill produces:

- original atomic claim
- evidence summary
- exact source or notebook citation
- verdict: `[REAL]`, `[FALSO]`, or `[NO COMPROBABLE]`
- brief confidence or ambiguity note

### 8. Optional Final Critique

After verdicts, the skill offers an optional final technical critique or truthfulness report.

Rules:

- always offer
- never emit automatically
- if user requests it, do not use caveman style for the critique content

## Output Format Design

Default response format should contain:

1. `Brainstorm Summary`
2. `Decision Log`
3. `Atomic Claims`
4. `Research Path`
5. `Verdicts`
6. `Optional Next Step`

`Decision Log` is short and visible. It explains operational choices, for example:

- why content was classified as political
- why NotebookLM-only evidence was enough, or not enough
- why mandatory Argentine sources were activated

This provides traceability without exposing private chain-of-thought.

## Repository Artifacts

### `fact-checking-notebooklm/SKILL.md`

Must include at minimum the user-requested headings:

- `NAME`
- `DESCRIPTION`
- `LOGIC_FLOW`
- `RESEARCH_RULES`

Additional sections are justified:

- `DEPENDENCY_CHECK`
- `OUTPUT_FORMAT`
- `EXAMPLES`
- `FAILURE_MODES`

### `README.md`

Should cover:

- purpose
- install steps
- exact MCP dependency
- usage examples
- political/news special handling
- optional critique behavior
- limitations and trust model

The repository will use a root-level `README.md` so GitHub landing page immediately explains installation and usage. The skill folder itself stays packaging-focused.

### `references/`

Purpose:

- hold reusable prompt templates and source policy guidance
- keep `SKILL.md` focused and readable

Files:

- `research-prompt-template.md`
- `output-template.md`
- `source-policy.md`

### `scripts/`

PowerShell helpers:

- `check_notebooklm_mcp.ps1`: detect installed command/package
- `install_notebooklm_mcp.ps1`: install exact package with fallback order
- `validate_skill_repo.ps1`: validate required repository structure and files

### `examples/`

Files:

- `political-news-input.md`
- `expected-behavior.md`

Example must demonstrate:

- brainstorming first
- politics/news classification
- activation of mandatory Argentine sources
- verdict table
- optional critique offered, not auto-generated

### `evals/evals.json`

Seed prompts should cover:

- Argentine political news claim
- economic claim
- mixed text with opinions and facts
- non-verifiable claim
- case where notebooks are sufficient
- case where mandatory sources are required

### GitHub Actions

`ci.yml` should:

- validate file structure
- run PowerShell validation script
- verify `evals.json` parses

`package.yml` should:

- package skill directory into build artifact
- keep release flow lightweight

## Testing Strategy

Because this is a skill repository, validation should focus on repository correctness and prompt coverage, not fake end-to-end NotebookLM automation inside CI.

Validation layers:

1. structure validation through script
2. JSON parsing validation for eval files
3. manual scenario examples for behavior review
4. optional later skill-trigger evaluation expansion

## Git And Publishing Plan

Publishing target is existing remote repository:

- remote: `origin`
- URL: `https://github.com/adrianabadin/chequeador-de-hechos`

Implementation should rely on normal `git` workflow. `gh` may be used if later confirmed available, but must not be mandatory for success.

## Non-Goals

- Building a custom NotebookLM client wrapper unrelated to actual MCP package
- Replacing NotebookLM with generic web search as default path
- Auto-emitting final critique without user request
- Hardcoding only one package manager for MCP installation
- Forcing Argentine source restrictions on all topics, including non-news and non-political content

## Open Decisions Already Resolved With User

- product scope: full repository product
- repository destination: existing GitHub repository
- skill language: bilingual ES/EN
- critique behavior: optional only
- package to install when missing: `notebooklm-mcp-cli`
- communication mode during build: caveman

## Implementation Readiness

This design is sufficiently specific to support an implementation plan. Main code and content work will consist of:

- writing production `SKILL.md`
- writing docs and references
- adding helper PowerShell scripts
- adding eval fixtures and examples
- adding CI workflows
- validating repository structure
- committing and pushing to remote repository
