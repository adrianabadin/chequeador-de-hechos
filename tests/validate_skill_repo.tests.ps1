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

$realReadme = Get-Content -LiteralPath (Join-Path $repoRoot 'README.md') -Raw
if ($realReadme -notmatch 'notebooklm-mcp-cli') {
    throw 'README.md must mention notebooklm-mcp-cli.'
}
if ($realReadme -notmatch 'optional final critique') {
    throw 'README.md must explain optional final critique behavior.'
}

'PASS validate_skill_repo.tests.ps1'