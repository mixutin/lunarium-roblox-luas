#requires -Version 5.1
<#
.SYNOPSIS
    Send a Luau file to a Volt client, wait briefly, and print matching log lines.

.EXAMPLE
    .\run-and-log.ps1 -ScriptPath .\diag.luau -ClientId 11116 -Pattern '\[diag\]'

.EXAMPLE
    .\run-and-log.ps1 -ScriptPath .\esp.luau -ClientId 11116 -Pattern 'MyESP' -Tail 100 -WaitMs 2000
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$ScriptPath,

    [Parameter(Mandatory = $true)]
    [string]$ClientId,

    [string]$Pattern = '\[diag\]',

    [int]$Tail = 80,

    [int]$WaitMs = 1200
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ScriptPath)) {
    throw "Script not found: $ScriptPath"
}

$resolved = (Resolve-Path -LiteralPath $ScriptPath).Path
Write-Host "Sending $resolved to client $ClientId ..."
& volt run --client $ClientId $resolved
if ($LASTEXITCODE -ne 0) {
    throw "volt run failed with exit code $LASTEXITCODE"
}

Start-Sleep -Milliseconds $WaitMs

& volt logs --client $ClientId --tail $Tail 2>&1 |
    Select-String -Pattern $Pattern |
    ForEach-Object { $_.Line }
