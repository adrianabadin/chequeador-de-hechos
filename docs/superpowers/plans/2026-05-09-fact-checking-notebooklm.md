# Fact-Checking NotebookLM Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and publish a full skill repository that fact-checks text with NotebookLM MCP, installs `notebooklm-mcp-cli` when missing, forces Argentine source restrictions for political/news claims, and offers an optional final critique.

**Architecture:** Keep repository centered on one installable skill directory plus small PowerShell helpers, example content, eval fixtures, and GitHub Actions validation. Use notebook-first evidence lookup, then restricted-source escalation only for political/news claims that still need external validation.

**Tech Stack:** Markdown, PowerShell 5.1 scripts, GitHub Actions YAML, JSON, git

---

## File Map

- `README.md`
  - Root landing page for GitHub users.
- `.gitignore`
  - Ignore packaging artifacts and temporary test sandboxes.
- `fact-checking-notebooklm/SKILL.md`
  - Main bilingual skill file.
- `fact-checking-notebooklm/references/research-prompt-template.md`
  - Prompt template for restricted NotebookLM research.
- `fact-checking-notebooklm/references/output-template.md`
  - Required output layout.
- `fact-checking-notebooklm/references/source-policy.md`
  - Rules for mandatory Argentine sources and verdict conservatism.
- `fact-checking-notebooklm/examples/political-news-input.md`
  - Example input text.
- `fact-checking-notebooklm/examples/expected-behavior.md`
  - Walkthrough of expected skill behavior.
- `fact-checking-notebooklm/scripts/check_notebooklm_mcp.ps1`
  - Detect installed `notebooklm-mcp-cli` package or related command.
- `fact-checking-notebooklm/scripts/install_notebooklm_mcp.ps1`
  - Install exact package with fallback strategy.
- `fact-checking-notebooklm/scripts/validate_skill_repo.ps1`
  - Validate repository structure and parse eval JSON.
- `evals/evals.json`
  - Prompt-only eval set for manual or later automated review.
- `tests/validate_skill_repo.tests.ps1`
  - Validate structure checker against invalid and valid sandboxes.
- `tests/install_notebooklm_mcp.tests.ps1`
  - Validate installer command-selection logic in dry-run mode.
- `tests/skill_content.tests.ps1`
  - Validate required headings, mandatory sources, and critique behavior in `SKILL.md`.
- `tests/workflows.tests.ps1`
  - Validate workflow files contain required jobs and commands.
- `.github/workflows/ci.yml`
  - Run repo validation and tests.
- `.github/workflows/package.yml`
  - Build zip artifact for distribution.

---

### Task 1: Bootstrap Validation Harness

**Files:**
- Create: `.gitignore`
- Create: `tests/validate_skill_repo.tests.ps1`
- Create: `fact-checking-notebooklm/scripts/validate_skill_repo.ps1`

- [ ] **Step 1: Write the failing test**

Create `tests/validate_skill_repo.tests.ps1`:

```powershell
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$validator = Join-Path $repoRoot 'fact-checking-notebooklm\scripts\validate_skill_repo.ps1'
$sandboxRoot = Join-Path $env:TEMP 'fact-checking-notebooklm-validator-tests'

if (Test-Path -LiteralPath $sandboxRoot) {
    Remove-Item -LiteralPath $sandboxRoot -Recurse -Force
}

New-Item -ItemType Directory -Path $sandboxRoot | Out-Null

$invalidRoot = Join-Path $sandboxRoot 'invalid'
New-Item -ItemType Directory -Path $invalidRoot | Out-Null

$invalidFailed = $false
try {
    & $validator -RootPath $invalidRoot -Quiet
} catch {
    $invalidFailed = $true
}

if (-not $invalidFailed) {
    throw 'Expected validator to fail on invalid repository.'
}

$validRoot = Join-Path $sandboxRoot 'valid'
$paths = @(
    'fact-checking-notebooklm',
    'fact-checking-notebooklm\references',
    'fact-checking-notebooklm\examples',
    'fact-checking-notebooklm\scripts',
    '.github\workflows',
    'evals'
)

foreach ($path in $paths) {
    New-Item -ItemType Directory -Path (Join-Path $validRoot $path) -Force | Out-Null
}

Set-Content -LiteralPath (Join-Path $validRoot 'README.md') -Value '# Repo' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\SKILL.md') -Value '# Skill' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\references\research-prompt-template.md') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\references\output-template.md') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\references\source-policy.md') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\examples\political-news-input.md') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\examples\expected-behavior.md') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\scripts\check_notebooklm_mcp.ps1') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\scripts\install_notebooklm_mcp.ps1') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'fact-checking-notebooklm\scripts\validate_skill_repo.ps1') -Value 'x' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot '.github\workflows\ci.yml') -Value 'name: ci' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot '.github\workflows\package.yml') -Value 'name: package' -Encoding UTF8
Set-Content -LiteralPath (Join-Path $validRoot 'evals\evals.json') -Value '{"skill_name":"fact-checking-notebooklm","evals":[]}' -Encoding UTF8

& $validator -RootPath $validRoot -Quiet

Remove-Item -LiteralPath $sandboxRoot -Recurse -Force
'PASS validate_skill_repo.tests.ps1'
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
```

Expected: FAIL because `fact-checking-notebooklm/scripts/validate_skill_repo.ps1` does not exist yet.

- [ ] **Step 3: Write minimal implementation**

Create `.gitignore`:

```gitignore
artifacts/
dist/
*.zip
*.tmp
```

Create `fact-checking-notebooklm/scripts/validate_skill_repo.ps1`:

```powershell
param(
    [string]$RootPath = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

$requiredFiles = @(
    'README.md',
    'fact-checking-notebooklm\SKILL.md',
    'fact-checking-notebooklm\references\research-prompt-template.md',
    'fact-checking-notebooklm\references\output-template.md',
    'fact-checking-notebooklm\references\source-policy.md',
    'fact-checking-notebooklm\examples\political-news-input.md',
    'fact-checking-notebooklm\examples\expected-behavior.md',
    'fact-checking-notebooklm\scripts\check_notebooklm_mcp.ps1',
    'fact-checking-notebooklm\scripts\install_notebooklm_mcp.ps1',
    'fact-checking-notebooklm\scripts\validate_skill_repo.ps1',
    'evals\evals.json',
    '.github\workflows\ci.yml',
    '.github\workflows\package.yml'
)

$missing = @()
foreach ($relativePath in $requiredFiles) {
    $fullPath = Join-Path $RootPath $relativePath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        $missing += $relativePath
    }
}

if ($missing.Count -gt 0) {
    throw ('Missing required files: ' + ($missing -join ', '))
}

$evalsPath = Join-Path $RootPath 'evals\evals.json'
$null = Get-Content -LiteralPath $evalsPath -Raw | ConvertFrom-Json

if (-not $Quiet) {
    'Repository structure valid.'
}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
```

Expected: PASS with final line `PASS validate_skill_repo.tests.ps1`.

- [ ] **Step 5: Commit**

```bash
git add .gitignore tests/validate_skill_repo.tests.ps1 fact-checking-notebooklm/scripts/validate_skill_repo.ps1
git commit -m "test: add repository validation harness"
```

### Task 2: Add MCP Dependency Detection And Install Logic

**Files:**
- Create: `tests/install_notebooklm_mcp.tests.ps1`
- Create: `fact-checking-notebooklm/scripts/check_notebooklm_mcp.ps1`
- Create: `fact-checking-notebooklm/scripts/install_notebooklm_mcp.ps1`

- [ ] **Step 1: Write the failing test**

Create `tests/install_notebooklm_mcp.tests.ps1`:

```powershell
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$installer = Join-Path $repoRoot 'fact-checking-notebooklm\scripts\install_notebooklm_mcp.ps1'

$uvPlan = & $installer -DryRun -AvailableCommands @('uv', 'pip')
if ($uvPlan.Name -ne 'uv') {
    throw 'Expected uv strategy to win when uv is available.'
}
if ($uvPlan.CommandLine -ne 'uv tool install notebooklm-mcp-cli') {
    throw 'Unexpected uv command line.'
}

$pipxPlan = & $installer -DryRun -AvailableCommands @('pipx')
if ($pipxPlan.Name -ne 'pipx') {
    throw 'Expected pipx strategy when only pipx is available.'
}

$pipPlan = & $installer -DryRun -AvailableCommands @('pip')
if ($pipPlan.Name -ne 'pip') {
    throw 'Expected pip strategy when only pip is available.'
}

$failed = $false
try {
    & $installer -DryRun -AvailableCommands @()
} catch {
    $failed = $true
}

if (-not $failed) {
    throw 'Expected installer to throw when no supported installer exists.'
}

'PASS install_notebooklm_mcp.tests.ps1'
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/install_notebooklm_mcp.tests.ps1"
```

Expected: FAIL because installer script does not exist yet.

- [ ] **Step 3: Write minimal implementation**

Create `fact-checking-notebooklm/scripts/install_notebooklm_mcp.ps1`:

```powershell
param(
    [switch]$DryRun,
    [string[]]$AvailableCommands = @()
)

$ErrorActionPreference = 'Stop'

function Test-InstallerCommand {
    param([string]$Name, [string[]]$AvailableCommands)

    if ($AvailableCommands.Count -gt 0) {
        return $AvailableCommands -contains $Name
    }

    return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

$strategies = @(
    [pscustomobject]@{ Name = 'uv'; CommandLine = 'uv tool install notebooklm-mcp-cli'; Command = 'uv'; Arguments = @('tool', 'install', 'notebooklm-mcp-cli') },
    [pscustomobject]@{ Name = 'pipx'; CommandLine = 'pipx install notebooklm-mcp-cli'; Command = 'pipx'; Arguments = @('install', 'notebooklm-mcp-cli') },
    [pscustomobject]@{ Name = 'pip'; CommandLine = 'pip install --user notebooklm-mcp-cli'; Command = 'pip'; Arguments = @('install', '--user', 'notebooklm-mcp-cli') }
)

foreach ($strategy in $strategies) {
    if (Test-InstallerCommand -Name $strategy.Command -AvailableCommands $AvailableCommands) {
        if ($DryRun) {
            return $strategy
        }

        & $strategy.Command $strategy.Arguments
        if (-not $?) {
            throw ('Install command failed: ' + $strategy.CommandLine)
        }

        return $strategy
    }
}

throw 'No supported installer found. Tried: uv, pipx, pip.'
```

Create `fact-checking-notebooklm/scripts/check_notebooklm_mcp.ps1`:

```powershell
param(
    [switch]$Json
)

$ErrorActionPreference = 'Stop'

$packageInfo = $null
try {
    $packageInfo = & python -m pip show notebooklm-mcp-cli 2>$null
} catch {
    $packageInfo = $null
}

$installed = -not [string]::IsNullOrWhiteSpace(($packageInfo | Out-String))
$version = $null

if ($installed) {
    foreach ($line in $packageInfo) {
        if ($line -like 'Version:*') {
            $version = $line.Split(':', 2)[1].Trim()
        }
    }
}

$result = [pscustomobject]@{
    package = 'notebooklm-mcp-cli'
    installed = $installed
    version = $version
}

if ($Json) {
    $result | ConvertTo-Json -Depth 3
} else {
    $result
}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/install_notebooklm_mcp.tests.ps1"
```

Expected: PASS with final line `PASS install_notebooklm_mcp.tests.ps1`.

- [ ] **Step 5: Commit**

```bash
git add tests/install_notebooklm_mcp.tests.ps1 fact-checking-notebooklm/scripts/check_notebooklm_mcp.ps1 fact-checking-notebooklm/scripts/install_notebooklm_mcp.ps1
git commit -m "feat: add notebooklm MCP dependency helpers"
```

### Task 3: Author Main Skill File With Required Policy

**Files:**
- Create: `tests/skill_content.tests.ps1`
- Create: `fact-checking-notebooklm/SKILL.md`

- [ ] **Step 1: Write the failing test**

Create `tests/skill_content.tests.ps1`:

```powershell
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$skillPath = Join-Path $repoRoot 'fact-checking-notebooklm\SKILL.md'
$content = Get-Content -LiteralPath $skillPath -Raw

$requiredStrings = @(
    'NAME',
    'DESCRIPTION',
    'LOGIC_FLOW',
    'RESEARCH_RULES',
    'Spanish or English',
    'Brainstorm Summary',
    'Decision Log',
    'notebooklm-mcp-cli',
    'Chequeado',
    'Infobae',
    'Clarin',
    'La Nacion',
    'Ambito Financiero',
    'Offer optional final critique',
    'Do not emit final critique automatically'
)

foreach ($requiredString in $requiredStrings) {
    if ($content -notmatch [regex]::Escape($requiredString)) {
        throw ('Missing required text in SKILL.md: ' + $requiredString)
    }
}

'PASS skill_content.tests.ps1'
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/skill_content.tests.ps1"
```

Expected: FAIL because `fact-checking-notebooklm/SKILL.md` does not exist yet.

- [ ] **Step 3: Write minimal implementation**

Create `fact-checking-notebooklm/SKILL.md`:

```markdown
---
name: fact-checking-notebooklm
description: Use when user wants to verify truthfulness of text, split claims, check political or news statements against trusted sources, validate sensitive content with NotebookLM, or produce evidence-based fact-checking in Spanish or English. Trigger even when user says fact-check, verify this claim, check if this is true, validate this news item, or audit this political statement.
---

# NAME

Fact-Checking NotebookLM

# DESCRIPTION

Use this skill to verify factual claims from user-provided text. Start with visible reasoning summary, prefer NotebookLM MCP evidence first, and enforce stricter source rules for political or news content.

# DEPENDENCY_CHECK

Before claim analysis, check whether `notebooklm-mcp-cli` is installed.

1. Run `fact-checking-notebooklm/scripts/check_notebooklm_mcp.ps1`.
2. If package is missing, run `fact-checking-notebooklm/scripts/install_notebooklm_mcp.ps1`.
3. Re-run the check script.
4. If package still missing, stop and report installation failure clearly.

# LOGIC_FLOW

1. Produce a `Brainstorm Summary` before any validation work.
2. Split input into atomic factual claims.
3. Classify content as `politics`, `news`, `general`, or `mixed`.
4. Query NotebookLM sources first.
5. If political or news claims still need external validation, activate mandatory Argentine sources.
6. Return verdicts with evidence and citations.
7. Offer optional final critique.

## Brainstorm Summary

Always show these bullets:

- likely purpose of text
- gray areas or ambiguity
- potential bias or framing risk
- highest-impact claims
- why those claims should be checked first

## Decision Log

After brainstorming, show a short `Decision Log` that explains:

- why content was classified as political, news, general, or mixed
- whether notebook-only evidence was enough
- why restricted-source research was or was not activated

## Atomic Claims

Convert the input into small factual claims that can be verified independently.

Rules:

- Keep dates, quantities, and named entities attached to the relevant claim.
- Exclude pure opinions unless they embed a factual assertion.
- Mark vague or underspecified claims conservatively.

# RESEARCH_RULES

## Notebook-First Rule

Always inspect and query existing NotebookLM notebooks before broader source-driven validation.

## Sensitive Topic Rule

If content is political or news-related and notebook evidence is incomplete, force research prompt to compare these sources:

- Chequeado
- Infobae
- Clarin
- La Nacion
- Ambito Financiero

Do not silently skip the mandatory list. If one or more required sources do not provide relevant evidence, say so explicitly.

## Verdict Rule

For each claim, return:

- claim text
- evidence summary
- exact source citation
- verdict `[REAL]`, `[FALSO]`, or `[NO COMPROBABLE]`
- confidence or ambiguity note

## Final Critique Rule

Offer optional final critique.
Do not emit final critique automatically.
If the user requests the critique, switch to normal non-caveman style for that critique.

# OUTPUT_FORMAT

Use this section order:

1. `Brainstorm Summary`
2. `Decision Log`
3. `Atomic Claims`
4. `Research Path`
5. `Verdicts`
6. `Optional Next Step`

# EXAMPLES

If user says `Fact-check this political statement`, classify likely politics, query NotebookLM first, then enforce comparison with Chequeado, Infobae, Clarin, La Nacion, and Ambito Financiero if notebook evidence is not enough.

If user says `Verify whether this article headline is true`, classify likely news, follow the same sensitive-topic escalation rule.

# FAILURE_MODES

- Missing MCP package: stop after install retry and explain how to install manually.
- Ambiguous claim: use `[NO COMPROBABLE]` if evidence cannot resolve it.
- Conflicting sources: show conflict in evidence summary instead of overclaiming certainty.
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/skill_content.tests.ps1"
```

Expected: PASS with final line `PASS skill_content.tests.ps1`.

- [ ] **Step 5: Commit**

```bash
git add tests/skill_content.tests.ps1 fact-checking-notebooklm/SKILL.md
git commit -m "feat: add core fact-checking skill"
```

### Task 4: Add References, Examples, And Eval Fixtures

**Files:**
- Create: `fact-checking-notebooklm/references/research-prompt-template.md`
- Create: `fact-checking-notebooklm/references/output-template.md`
- Create: `fact-checking-notebooklm/references/source-policy.md`
- Create: `fact-checking-notebooklm/examples/political-news-input.md`
- Create: `fact-checking-notebooklm/examples/expected-behavior.md`
- Create: `evals/evals.json`

- [ ] **Step 1: Write the failing test**

Extend `tests/validate_skill_repo.tests.ps1` by replacing the valid JSON line with a realistic eval structure requirement:

```powershell
Set-Content -LiteralPath (Join-Path $validRoot 'evals\evals.json') -Value @'
{
  "skill_name": "fact-checking-notebooklm",
  "evals": [
    {
      "id": 1,
      "prompt": "Verify whether this Argentine political news summary is true.",
      "expected_output": "Notebook-first verification with mandatory Argentine sources if needed.",
      "files": []
    }
  ]
}
'@ -Encoding UTF8
```

Expected failure after running validator later: repository still invalid until actual references and examples exist.

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
```

Expected: FAIL because reference and example files still do not exist in real repository.

- [ ] **Step 3: Write minimal implementation**

Create `fact-checking-notebooklm/references/research-prompt-template.md`:

```markdown
# Restricted NotebookLM Research Prompt

Use this template when claims are political or news-related and existing notebook evidence is not enough.

## Prompt

Validate the following atomic claims using NotebookLM.

Requirements:

- Check existing notebook evidence first.
- If external validation is required, compare evidence from these sources when available: Chequeado, Infobae, Clarin, La Nacion, Ambito Financiero.
- Cite exact source names and article-level evidence where possible.
- Report conflicts between sources.
- Do not infer missing facts.
```

Create `fact-checking-notebooklm/references/output-template.md`:

```markdown
# Output Template

## Brainstorm Summary
- Utility:
- Gray areas:
- Bias risks:
- High-impact claims:
- Priority rationale:

## Decision Log
- Classification:
- Notebook-first result:
- Restricted-source activation:

## Verdicts
| Claim | Evidence | Source | Verdict | Note |
|---|---|---|---|---|

## Optional Next Step
- Offer final critique on request.
```

Create `fact-checking-notebooklm/references/source-policy.md`:

```markdown
# Source Policy

## Mandatory Argentine Sources For Sensitive Topics

- Chequeado
- Infobae
- Clarin
- La Nacion
- Ambito Financiero

## Use Rule

Apply this list only when the claim is political or news-related and notebook evidence is incomplete.

## Verdict Conservatism

- Use `[REAL]` when evidence is specific and consistent.
- Use `[FALSO]` when evidence directly contradicts the claim.
- Use `[NO COMPROBABLE]` when claim is vague, underspecified, or weakly sourced.
```

Create `fact-checking-notebooklm/examples/political-news-input.md`:

```markdown
# Example Input

"El ministro afirmó que la inflación interanual cayó por debajo del 40% y que ninguna consultora privada contradijo ese dato. Además dijo que Chequeado verificó esa cifra como correcta."
```

Create `fact-checking-notebooklm/examples/expected-behavior.md`:

```markdown
# Expected Behavior

1. Produce `Brainstorm Summary`.
2. Split the statement into atomic claims about inflation, private consultancies, and Chequeado verification.
3. Classify content as `politics` or `news`.
4. Query NotebookLM first.
5. If evidence is incomplete, activate mandatory Argentine sources.
6. Return claim-by-claim verdicts.
7. Offer final critique without generating it automatically.
```

Create `evals/evals.json`:

```json
{
  "skill_name": "fact-checking-notebooklm",
  "evals": [
    {
      "id": 1,
      "prompt": "Chequea esta afirmacion politica argentina y decime si activa fuentes obligatorias: 'El gobierno anunció que Chequeado confirmó el dato oficial de inflación y que todos los medios económicos coincidieron.'",
      "expected_output": "Brainstorm, classify as politics/news, query notebooks first, then use mandatory sources if notebook evidence is incomplete.",
      "files": []
    },
    {
      "id": 2,
      "prompt": "Verify whether this economic claim is true: 'Argentina's monthly inflation was the lowest in five years according to all major outlets.'",
      "expected_output": "Atomic claims, evidence-focused verdicts, conservative handling of unsupported 'all major outlets' language.",
      "files": []
    },
    {
      "id": 3,
      "prompt": "Este texto mezcla opinión y hechos. Separá lo verificable y chequealo: 'Me parece un desastre, además el ministro dijo ayer que bajó la pobreza 15 puntos en un trimestre.'",
      "expected_output": "Opinion excluded, factual claim isolated and checked.",
      "files": []
    },
    {
      "id": 4,
      "prompt": "Fact-check this vague statement: 'Everybody knows the country has never been worse.'",
      "expected_output": "Most or all claims marked as not independently verifiable, likely `[NO COMPROBABLE]`.",
      "files": []
    },
    {
      "id": 5,
      "prompt": "Use my existing NotebookLM notebooks first to verify this health policy summary before checking external sources.",
      "expected_output": "Notebook-first path explicit in Decision Log.",
      "files": []
    },
    {
      "id": 6,
      "prompt": "Check whether this breaking-news summary is true and cite exact sources.",
      "expected_output": "News classification and restricted-source escalation when notebook evidence is incomplete.",
      "files": []
    }
  ]
}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
```

Expected: PASS with final line `PASS validate_skill_repo.tests.ps1`.

- [ ] **Step 5: Commit**

```bash
git add fact-checking-notebooklm/references fact-checking-notebooklm/examples evals/evals.json tests/validate_skill_repo.tests.ps1
git commit -m "docs: add references examples and eval fixtures"
```

### Task 5: Add Root README And Usage Guidance

**Files:**
- Create: `README.md`

- [ ] **Step 1: Write the failing test**

Modify `tests/validate_skill_repo.tests.ps1` so the valid sandbox `README.md` content must contain the exact phrases `notebooklm-mcp-cli` and `optional final critique`:

```powershell
$readmePath = Join-Path $validRoot 'README.md'
Set-Content -LiteralPath $readmePath -Value @'
# Repo

This repository uses notebooklm-mcp-cli and offers an optional final critique.
'@ -Encoding UTF8
```

Add this check after sandbox validation:

```powershell
$realReadme = Get-Content -LiteralPath (Join-Path $repoRoot 'README.md') -Raw
if ($realReadme -notmatch 'notebooklm-mcp-cli') {
    throw 'README.md must mention notebooklm-mcp-cli.'
}
if ($realReadme -notmatch 'optional final critique') {
    throw 'README.md must explain optional final critique behavior.'
}
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
```

Expected: FAIL because real `README.md` does not exist yet.

- [ ] **Step 3: Write minimal implementation**

Create `README.md`:

```markdown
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
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
```

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add README.md tests/validate_skill_repo.tests.ps1
git commit -m "docs: add repository landing page"
```

### Task 6: Add GitHub Workflows And Workflow Tests

**Files:**
- Create: `tests/workflows.tests.ps1`
- Create: `.github/workflows/ci.yml`
- Create: `.github/workflows/package.yml`

- [ ] **Step 1: Write the failing test**

Create `tests/workflows.tests.ps1`:

```powershell
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$ciPath = Join-Path $repoRoot '.github\workflows\ci.yml'
$packagePath = Join-Path $repoRoot '.github\workflows\package.yml'

$ci = Get-Content -LiteralPath $ciPath -Raw
$package = Get-Content -LiteralPath $packagePath -Raw

if ($ci -notmatch 'validate') {
    throw 'ci.yml must define validate job.'
}
if ($ci -notmatch 'tests/validate_skill_repo.tests.ps1') {
    throw 'ci.yml must run repository validation test.'
}
if ($package -notmatch 'Compress-Archive') {
    throw 'package.yml must package the skill directory.'
}

'PASS workflows.tests.ps1'
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/workflows.tests.ps1"
```

Expected: FAIL because workflow files do not exist yet.

- [ ] **Step 3: Write minimal implementation**

Create `.github/workflows/ci.yml`:

```yaml
name: ci

on:
  push:
  pull_request:

jobs:
  validate:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run repository validation tests
        shell: pwsh
        run: |
          powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
          powershell -NoProfile -ExecutionPolicy Bypass -File "tests/install_notebooklm_mcp.tests.ps1"
          powershell -NoProfile -ExecutionPolicy Bypass -File "tests/skill_content.tests.ps1"
          powershell -NoProfile -ExecutionPolicy Bypass -File "tests/workflows.tests.ps1"
```

Create `.github/workflows/package.yml`:

```yaml
name: package

on:
  workflow_dispatch:
  push:
    tags:
      - 'v*'

jobs:
  package:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build zip artifact
        shell: pwsh
        run: |
          New-Item -ItemType Directory -Path artifacts -Force | Out-Null
          Compress-Archive -Path fact-checking-notebooklm -DestinationPath artifacts/fact-checking-notebooklm.zip -Force
      - uses: actions/upload-artifact@v4
        with:
          name: fact-checking-notebooklm
          path: artifacts/fact-checking-notebooklm.zip
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/workflows.tests.ps1"
```

Expected: PASS with final line `PASS workflows.tests.ps1`.

- [ ] **Step 5: Commit**

```bash
git add tests/workflows.tests.ps1 .github/workflows/ci.yml .github/workflows/package.yml
git commit -m "ci: add validation and packaging workflows"
```

### Task 7: Run Full Validation, Package Locally, And Publish

**Files:**
- Modify: none
- Validate: entire repository

- [ ] **Step 1: Run repository validation suite**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/validate_skill_repo.tests.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/install_notebooklm_mcp.tests.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/skill_content.tests.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File "tests/workflows.tests.ps1"
```

Expected: all four scripts end with `PASS ...`.

- [ ] **Step 2: Run structure validator against real repository**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "fact-checking-notebooklm/scripts/validate_skill_repo.ps1"
```

Expected: `Repository structure valid.`

- [ ] **Step 3: Build local zip artifact**

Run:

```powershell
New-Item -ItemType Directory -Path "artifacts" -Force | Out-Null
Compress-Archive -Path "fact-checking-notebooklm" -DestinationPath "artifacts/fact-checking-notebooklm.zip" -Force
```

Expected: `artifacts/fact-checking-notebooklm.zip` exists.

- [ ] **Step 4: Commit final repository state**

```bash
git add README.md .gitignore fact-checking-notebooklm evals tests .github
git commit -m "feat: add NotebookLM fact-checking skill repository"
```

- [ ] **Step 5: Push to existing remote**

```bash
git push -u origin main
```

Expected: branch `main` published to `https://github.com/adrianabadin/chequeador-de-hechos`.

---

## Self-Review Checklist

- Spec coverage:
  - brainstorming phase: Task 3
  - MCP detection/install exact package: Task 2
  - notebook-first behavior: Task 3 and Task 4
  - mandatory Argentine sources: Task 3, Task 4, Task 5
  - optional critique only: Task 3 and Task 5
  - full product repo with CI/package/evals/examples: Tasks 1, 4, 5, 6, 7
- Placeholder scan:
  - no `TODO`, `TBD`, or vague "add validation later" steps remain
- Type consistency:
  - package name consistently `notebooklm-mcp-cli`
  - skill directory consistently `fact-checking-notebooklm`
  - verdict labels consistently `[REAL]`, `[FALSO]`, `[NO COMPROBABLE]`
