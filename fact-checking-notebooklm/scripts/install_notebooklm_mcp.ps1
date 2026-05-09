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