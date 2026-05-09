$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$skillPath = Join-Path $repoRoot 'fact-checking-notebooklm\SKILL.md'
$content = Get-Content -LiteralPath $skillPath -Raw

$requiredStrings = @(
    'NAME',
    'DESCRIPTION',
    'LOGIC_FLOW',
    'RESEARCH_RULES',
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