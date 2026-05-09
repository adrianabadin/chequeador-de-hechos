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