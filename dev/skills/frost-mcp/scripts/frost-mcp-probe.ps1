# Frost MCP probe: spawns `Frost.exe --mcp`, performs the stdio handshake,
# requests tools/list, prints the tool count and names, then kills the child.
# Usage: pwsh -File frost-mcp-probe.ps1 [-FrostPath <path>] [-Json]
param(
    [string]$FrostPath = "$env:LOCALAPPDATA\Frost\Frost.exe",
    [switch]$Json
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $FrostPath)) {
    throw "Frost.exe not found at $FrostPath - install Project Frost or pass -FrostPath."
}

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $FrostPath
$psi.Arguments = '--mcp'
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$proc = [System.Diagnostics.Process]::Start($psi)

function Send-Rpc($obj) {
    $proc.StandardInput.WriteLine(($obj | ConvertTo-Json -Compress -Depth 8))
    $proc.StandardInput.Flush()
}

function Read-Rpc([int]$timeoutMs = 15000) {
    $task = $proc.StandardOutput.ReadLineAsync()
    if (-not $task.Wait($timeoutMs)) { throw "Timed out waiting for Frost MCP response ($timeoutMs ms)." }
    return $task.Result
}

try {
    Send-Rpc @{
        jsonrpc = '2.0'; id = 1; method = 'initialize'
        params  = @{
            protocolVersion = '2024-11-05'
            capabilities    = @{}
            clientInfo      = @{ name = 'frost-mcp-probe'; version = '1.0' }
        }
    }
    $initRaw = Read-Rpc
    $init = $initRaw | ConvertFrom-Json
    if ($init.error) { throw "initialize failed: $($init.error.message)" }

    Send-Rpc @{ jsonrpc = '2.0'; method = 'notifications/initialized' }
    Send-Rpc @{ jsonrpc = '2.0'; id = 2; method = 'tools/list' }
    $toolsRaw = Read-Rpc
    $toolsResp = $toolsRaw | ConvertFrom-Json
    if ($toolsResp.error) { throw "tools/list failed: $($toolsResp.error.message)" }

    $tools = @($toolsResp.result.tools)
    if ($Json) {
        [pscustomobject]@{
            server        = $init.result.serverInfo
            protocol      = $init.result.protocolVersion
            toolCount     = $tools.Count
            tools         = $tools | ForEach-Object { $_.name }
        } | ConvertTo-Json -Depth 6
    } else {
        $server = $init.result.serverInfo
        Write-Output ("Frost MCP OK  server={0} {1}  protocol={2}  tools={3}" -f $server.name, $server.version, $init.result.protocolVersion, $tools.Count)
        Write-Output ("Tools: " + (($tools | ForEach-Object { $_.name }) -join ', '))
    }
}
finally {
    try { if (-not $proc.HasExited) { $proc.Kill() } } catch {}
    $proc.Dispose()
}
