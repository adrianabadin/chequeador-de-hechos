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