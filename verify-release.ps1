[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$ArchivePath
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifestPath = Join-Path $root 'release\manifest.json'

try {
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($ArchivePath)) {
        $ArchivePath = Join-Path $root ([string]$manifest.asset)
    }

    $resolvedArchive = (Resolve-Path -LiteralPath $ArchivePath -ErrorAction Stop).Path
    $file = Get-Item -LiteralPath $resolvedArchive
    $actualHash = (Get-FileHash -LiteralPath $resolvedArchive -Algorithm SHA256).Hash.ToUpperInvariant()
    $expectedHash = ([string]$manifest.sha256).ToUpperInvariant()

    if ($file.Length -ne [long]$manifest.sizeBytes) {
        throw "Size mismatch. Expected $($manifest.sizeBytes) bytes; received $($file.Length) bytes."
    }
    if ($actualHash -ne $expectedHash) {
        throw "SHA-256 mismatch. Expected $expectedHash; received $actualHash."
    }

    Write-Host "PASS: release integrity verified." -ForegroundColor Green
    Write-Host "Product:  $($manifest.product)"
    Write-Host "Version:  $($manifest.version)"
    Write-Host "Archive:  $resolvedArchive"
    Write-Host "SHA-256:  $actualHash"
    Write-Host "Platform: $($manifest.platforms -join ', ')"
    exit 0
} catch {
    Write-Host "FAIL: release verification failed." -ForegroundColor Red
    Write-Host $_.Exception.Message
    exit 1
}
