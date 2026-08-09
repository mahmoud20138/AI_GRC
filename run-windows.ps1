$ErrorActionPreference = 'Stop'

Set-Location -Path (Split-Path -Parent $MyInvocation.MyCommand.Path)

function Wait-AnyKey {
    Write-Host ""
    Write-Host "Press Enter to close this window..."
    [void][System.Console]::ReadLine()
}

function Test-PortFree {
    param([int]$Port)
    try {
        $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Port)
        $listener.Start()
        $listener.Stop()
        return $true
    } catch {
        return $false
    }
}

function Resolve-AvailablePort {
    param(
        [int]$StartPort,
        [int]$MaxPort = 8090
    )
    for ($port = $StartPort; $port -le $MaxPort; $port++) {
        if (Test-PortFree $port) {
            return $port
        }
    }
    return -1
}

function Get-LocalOllamaModels {
    try {
        $response = Invoke-RestMethod -Method Get -Uri 'http://127.0.0.1:11434/api/tags' -TimeoutSec 3
        return @($response.models | ForEach-Object {
            if ($_.name) { [string]$_.name }
            elseif ($_.model) { [string]$_.model }
        } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    } catch {
        return @()
    }
}

function Wait-TrialReady {
    param(
        [int]$Port,
        [int]$TimeoutSeconds = 90
    )
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSeconds)
    while ([DateTime]::UtcNow -lt $deadline) {
        try {
            $health = Invoke-RestMethod -Method Get -Uri "http://127.0.0.1:$Port/health" -TimeoutSec 2
            if ($health.status -eq 'ok') { return $true }
        } catch {
            # The application is still starting. Retry until the deadline.
        }
        Start-Sleep -Milliseconds 500
    }
    return $false
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "Docker is not installed or not on PATH. Install Docker Desktop first."
    Wait-AnyKey
    exit 1
}

$stubWasSpecified = -not [string]::IsNullOrWhiteSpace($env:TRIAL_STUB_AI)
$modelWasSpecified = -not [string]::IsNullOrWhiteSpace($env:TRIAL_LLM_MODEL)
$baseUrlWasSpecified = -not [string]::IsNullOrWhiteSpace($env:TRIAL_LLM_BASE_URL)
$localOllamaModels = @(Get-LocalOllamaModels)

if (-not $modelWasSpecified) {
    if ($localOllamaModels -contains 'GRC2-4b:latest') {
        $env:TRIAL_LLM_MODEL = 'GRC2-4b:latest'
    } elseif ($localOllamaModels.Count -gt 0) {
        $env:TRIAL_LLM_MODEL = $localOllamaModels[0]
    } else {
        $env:TRIAL_LLM_MODEL = 'GRC2-4b:latest'
    }
}
$env:TRIAL_LLM_BASE_URL = if ($baseUrlWasSpecified) { $env:TRIAL_LLM_BASE_URL } else { 'http://host.docker.internal:11434/v1' }

$autoDetectedOllama = $false
if (-not $stubWasSpecified) {
    if ($baseUrlWasSpecified -or ($localOllamaModels -contains $env:TRIAL_LLM_MODEL)) {
        $env:TRIAL_STUB_AI = '0'
        $autoDetectedOllama = -not $baseUrlWasSpecified
    } else {
        $env:TRIAL_STUB_AI = '1'
    }
}
$env:TRIAL_CONTAINER = if ([string]::IsNullOrWhiteSpace($env:TRIAL_CONTAINER)) { 'grc-simple' } else { $env:TRIAL_CONTAINER }

$defaultHostPort = 8000
if ([string]::IsNullOrWhiteSpace($env:TRIAL_HTTP_PORT)) {
    $hostPort = $defaultHostPort
} else {
    $requestedPort = 0
    if ((-not [int]::TryParse($env:TRIAL_HTTP_PORT, [ref]$requestedPort)) -or
        $requestedPort -lt 1 -or $requestedPort -gt 65535) {
        Write-Host "Invalid TRIAL_HTTP_PORT value: '$($env:TRIAL_HTTP_PORT)'."
        Write-Host "Expected a numeric port between 1 and 65535, such as 8000."
        Wait-AnyKey
        exit 1
    }
    $hostPort = $requestedPort
}

if ($args.Count -gt 0) {
    $file = $args[0]
} else {
    $file = (Get-ChildItem -Filter 'grc-simple-trial-*.tar.gz' -File | Select-Object -First 1).FullName
    if (-not $file) { $file = Join-Path (Get-Location) 'grc-simple-trial-1.3.2.tar.gz' }
}

if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
    $cwd = (Get-Location).Path
    Write-Host "File not found: $file"
    Write-Host ""
    Write-Host "Expected a tar file in: $cwd"
    Get-ChildItem -Path . -Filter 'grc-simple-trial-*.tar.gz' -File | ForEach-Object { Write-Host $_.Name }
    Write-Host ""
    Write-Host "Usage: run-windows.bat grc-simple-trial-1.3.2.tar.gz"
    Write-Host "or run without args to auto-pick the first grc-simple-trial-*.tar.gz file."
    Wait-AnyKey
    exit 1
}

if ($env:TRIAL_STUB_AI -eq '0') {
    if ($autoDetectedOllama) {
        Write-Host "Detected PC Ollama models: $($localOllamaModels -join ', ')"
    }
    Write-Host "Starting with model endpoint: $env:TRIAL_LLM_BASE_URL"
    Write-Host "If host Ollama is not running, launch it first and open the UI in STUB mode."
} else {
    Write-Host "Starting in offline mode (STUB_AI=1)."
    Write-Host "Set TRIAL_STUB_AI=0 before running if you want to connect to host Ollama."
}

Write-Host "Model provider: ollama ($env:TRIAL_LLM_MODEL)"
Write-Host "Loading image from: $file"

$load = & docker load --input $file 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker load failed."
    Write-Host $load
    Wait-AnyKey
    exit 1
}

$existingContainers = @(& docker ps -a --filter "name=^/$($env:TRIAL_CONTAINER)$" --format '{{.Names}}' 2>&1)
if ($LASTEXITCODE -ne 0) {
    Write-Host "Could not inspect existing Docker containers."
    Write-Host $existingContainers
    Wait-AnyKey
    exit 1
}
if ($existingContainers -contains $env:TRIAL_CONTAINER) {
    Write-Host "Replacing existing container: $($env:TRIAL_CONTAINER)"
    & docker rm -f "$($env:TRIAL_CONTAINER)" 2>&1 | Out-Null
}

$maxHostPort = [Math]::Min($hostPort + 90, 65535)
$resolvedPort = Resolve-AvailablePort -StartPort $hostPort -MaxPort $maxHostPort
if ($resolvedPort -lt 0) {
    Write-Host "No free port found between $hostPort and $maxHostPort."
    Write-Host "Set TRIAL_HTTP_PORT to a free port and try again."
    Wait-AnyKey
    exit 1
}
if ($resolvedPort -ne $hostPort) {
    Write-Host "Port $hostPort was busy; using port $resolvedPort."
}
$hostPort = $resolvedPort

Write-Host "Starting GRC Simple..."

$runArgs = @(
    'run','-d',"--name=$($env:TRIAL_CONTAINER)",
    '--init',
    '--add-host=host.docker.internal:host-gateway',
    '-p', "127.0.0.1:${hostPort}:8000",
    '-v', 'grc_data:/data',
    '--read-only',
    '--tmpfs=/tmp:rw,noexec,nosuid,size=64m',
    '--cap-drop=ALL',
    '--security-opt=no-new-privileges:true',
    '--pids-limit=256',
    '-e', "STUB_AI=$($env:TRIAL_STUB_AI)",
    '-e', "LLM_PROVIDER=ollama",
    '-e', "LLM_BASE_URL=$($env:TRIAL_LLM_BASE_URL)",
    '-e', "LLM_MODEL=$($env:TRIAL_LLM_MODEL)",
    '-e', "OLLAMA_BASE_URL=$($env:TRIAL_LLM_BASE_URL)",
    '-e', "OLLAMA_MODEL=$($env:TRIAL_LLM_MODEL)",
    'grc-simple-trial:1.3.2'
)

$start = & docker @runArgs 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker run failed. Check Docker is running and the image is loaded."
    Write-Host $start
    Wait-AnyKey
    exit 1
}

Write-Host "Waiting for the application to become ready..."
if (-not (Wait-TrialReady -Port $hostPort)) {
    Write-Host "The container started, but the application did not become ready within 90 seconds."
    Write-Host "Recent container logs:"
    & docker logs --tail 80 "$($env:TRIAL_CONTAINER)" 2>&1 | ForEach-Object { Write-Host $_ }
    Wait-AnyKey
    exit 1
}

Write-Host ""
Write-Host "Started container: $start"
Write-Host "Open:              http://localhost:$hostPort"
Write-Host "Stop with:         docker stop $($env:TRIAL_CONTAINER)"
Write-Host "Start again with:  docker start $($env:TRIAL_CONTAINER)"
Write-Host "Logs:              docker logs $($env:TRIAL_CONTAINER)"
Write-Host "Tip: set TRIAL_HTTP_PORT to force a different host port."
Write-Host ""
if ($env:TRIAL_STUB_AI -eq '0') {
    Write-Host "Tip: TRIAL_STUB_AI=0 is using the host model endpoint."
} else {
    Write-Host "Tip: Set TRIAL_STUB_AI=0 and ensure Ollama is running for live model testing."
}

try {
    Start-Process "http://localhost:$hostPort" | Out-Null
} catch {
    Write-Host "Could not auto-open browser. Open http://localhost:$hostPort manually."
}

Wait-AnyKey
exit 0
