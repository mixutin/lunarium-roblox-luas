#requires -Version 5.1
<#
.SYNOPSIS
    Send a Luau script through the Volt CLI, wait briefly, and print its log output.

.DESCRIPTION
    Wraps `volt run` + `volt logs`. If -ClientId is omitted and -All is not set,
    the single connected client is auto-detected via `volt clients --json`.

.PARAMETER ScriptPath
    Path to the .lua/.luau file to send.

.PARAMETER ClientId
    Connected client ID from `volt clients`. Optional when exactly one client is connected.

.PARAMETER All
    Send to every connected client (`volt run --all`).

.PARAMETER Pattern
    Optional regex used to filter log lines (e.g. '\[diag\]'). Omit to print all tail entries.

.PARAMETER Tail
    Number of retained log entries to read (default 100, max 10000).

.PARAMETER WaitMs
    Milliseconds to wait after sending before reading logs (default 1500).

.PARAMETER Follow
    Stream logs live after sending (blocks until Ctrl+C).

.EXAMPLE
    .\volt-run.ps1 -ScriptPath .\diag.luau -ClientId 11116 -Pattern '\[diag\]'

.EXAMPLE
    .\volt-run.ps1 -ScriptPath .\esp.luau -Pattern 'MyESP'
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$ScriptPath,

    [string]$ClientId,

    [switch]$All,

    [string]$Pattern,

    [int]$Tail = 100,

    [int]$WaitMs = 1500,

    [switch]$Follow
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ScriptPath)) {
    throw "Script not found: $ScriptPath"
}
$resolved = (Resolve-Path -LiteralPath $ScriptPath).Path

function Get-Clients {
    $raw = & volt clients --json
    if ($LASTEXITCODE -ne 0) {
        throw "volt clients failed with exit code $LASTEXITCODE"
    }
    $parsed = $raw | ConvertFrom-Json
    if (-not $parsed.ok) {
        throw "volt clients error: $($parsed.error)"
    }
    return @($parsed.data.clients)
}

if ($All -and $Follow) {
    throw "-Follow needs a single client. Pass -ClientId instead of -All."
}

$targetClients = @()
if (-not $All) {
    if ([string]::IsNullOrWhiteSpace($ClientId)) {
        $clients = @(Get-Clients)
        if ($clients.Count -eq 0) {
            throw "No connected Volt clients. Launch Roblox through Volt first."
        }
        if ($clients.Count -gt 1) {
            $ids = ($clients | ForEach-Object { "$($_.id) ($($_.username))" }) -join ', '
            throw "Multiple clients connected ($ids). Pass -ClientId or -All."
        }
        $ClientId = [string]$clients[0].id
        Write-Host "Auto-selected client $ClientId ($($clients[0].username))"
    }
    $targetClients = @([pscustomobject]@{ id = $ClientId; username = '' })
} else {
    $targetClients = @(Get-Clients)
    if ($targetClients.Count -eq 0) {
        throw "No connected Volt clients. Launch Roblox through Volt first."
    }
}

# --- send -------------------------------------------------------------------
if ($All) {
    $runRaw = & volt run --all $resolved --json
} else {
    $runRaw = & volt run --client $ClientId $resolved --json
}
if ($LASTEXITCODE -ne 0) {
    throw "volt run failed with exit code $LASTEXITCODE"
}
$run = $runRaw | ConvertFrom-Json
if (-not $run.ok) {
    throw "volt run error: $($run.error)"
}
foreach ($r in @($run.data.results)) {
    if ($r.success) {
        Write-Host "Sent to client $($r.clientId) ($($r.status))"
    } else {
        Write-Warning "Client $($r.clientId) failed: $($r.error)"
    }
}

# --- read logs --------------------------------------------------------------
if ($Follow) {
    & volt logs --client $ClientId --tail $Tail --follow
    exit $LASTEXITCODE
}

Start-Sleep -Milliseconds $WaitMs

$allEntries = @()
foreach ($c in $targetClients) {
    $cid = [string]$c.id
    $logRaw = & volt logs --client $cid --tail $Tail --json
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "volt logs failed for client $cid with exit code $LASTEXITCODE"
        continue
    }
    $log = $logRaw | ConvertFrom-Json
    if (-not $log.ok) {
        Write-Warning "volt logs error for client ${cid}: $($log.error)"
        continue
    }
    foreach ($e in @($log.data.entries)) {
        $allEntries += [pscustomobject]@{ ClientId = $cid; Entry = $e }
    }
}

$entries = @($allEntries)
if ($Pattern) {
    $entries = @($entries | Where-Object { $_.Entry.content -match $Pattern })
}

if ($entries.Count -eq 0) {
    if ($Pattern) {
        Write-Host "No log entries matched pattern: $Pattern"
    } else {
        Write-Host "No log entries returned."
    }
    exit 0
}

$multi = $targetClients.Count -gt 1
foreach ($item in $entries) {
    $e = $item.Entry
    $ts = '--:--:--'
    try {
        $ts = [DateTimeOffset]::FromUnixTimeMilliseconds([int64]$e.timestampMs).LocalDateTime.ToString('HH:mm:ss')
    } catch {
    }
    $sev = if ($e.severity) { $e.severity.ToUpperInvariant() } else { 'LOG' }
    if ($multi) {
        Write-Host "[$ts][$sev][$($item.ClientId)] $($e.content)"
    } else {
        Write-Host "[$ts][$sev] $($e.content)"
    }
}
