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