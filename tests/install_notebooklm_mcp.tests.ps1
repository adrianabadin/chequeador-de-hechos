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

'PASS install_notebooklm_mcp.tests.ps1'