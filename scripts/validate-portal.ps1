[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location -LiteralPath $root

$violations = New-Object System.Collections.Generic.List[string]

function Add-Violation {
    param([string]$Message)
    $violations.Add($Message)
}

$tracked = @(& git ls-files 2>&1)
if ($LASTEXITCODE -ne 0) {
    throw "Unable to enumerate tracked portal files: $($tracked -join ' ')"
}
if ($tracked.Count -eq 0) {
    throw 'No tracked files found. Stage the portal files before validation.'
}

$approvedArchivePath = 'grc-simple-trial-1.3.2.tar.gz'

$forbiddenExtensions = @(
    '.py', '.pyc', '.pyo', '.js', '.jsx', '.ts', '.tsx', '.java', '.class',
    '.cs', '.dll', '.go', '.rs', '.rb', '.php', '.db', '.sqlite', '.sqlite3',
    '.onnx', '.gguf', '.safetensors', '.bin', '.tar', '.gz', '.tgz', '.zip',
    '.7z', '.p12', '.pfx', '.pem', '.key'
)

$textExtensions = @('.md', '.txt', '.json', '.yml', '.yaml', '.sh', '.ps1', '.bat', '.svg', '.gitignore', '.gitattributes')
$privateKeyPattern = '-----BEGIN ' + '(?:RSA |EC |DSA |OPENSSH )?PRIVATE KEY-----'
$githubTokenPattern = '\b' + 'gh' + '[pousr]_[A-Za-z0-9]{20,}\b'
$awsKeyPattern = '\bAKIA[0-9A-Z]{16}\b'
$secretAssignmentPattern = '(?im)^\s*(?:api[_-]?key|access[_-]?token|client[_-]?secret|password)\s*[:=]\s*["'']?(?!example|placeholder|redacted|your-)[A-Za-z0-9_\-\/.+=]{20,}'

foreach ($relativePath in $tracked) {
    $normalized = $relativePath.Replace('\', '/')
    $leaf = [System.IO.Path]::GetFileName($normalized)
    $extension = [System.IO.Path]::GetExtension($leaf).ToLowerInvariant()
    if ([string]::IsNullOrEmpty($extension) -and $leaf.StartsWith('.')) {
        $extension = $leaf.ToLowerInvariant()
    }

    if (($forbiddenExtensions -contains $extension) -and $normalized -ne $approvedArchivePath) {
        Add-Violation "Forbidden file type: $normalized"
    }
    if ($normalized -match '(^|/)(?:\.git|\.env(?:\.|$)|data|uploads|models|ollama|__pycache__)(/|$)') {
        Add-Violation "Forbidden private or runtime path: $normalized"
    }
    if ($normalized -match '(^|/)(?:docs/superpowers|plans|specs|internal|diagnostics)(/|$)') {
        Add-Violation "Forbidden internal engineering path: $normalized"
    }

    $fullPath = Join-Path $root $relativePath
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        Add-Violation "Tracked file is missing from the working tree: $normalized"
        continue
    }
    $file = Get-Item -LiteralPath $fullPath
    if ($file.Length -gt 5MB -and $normalized -ne $approvedArchivePath) {
        Add-Violation "Tracked file exceeds 5 MB; release binaries belong in GitHub Releases: $normalized"
    }

    if ($textExtensions -contains $extension) {
        $content = Get-Content -LiteralPath $fullPath -Raw
        if ($content -match $privateKeyPattern) {
            Add-Violation "Possible private key marker in: $normalized"
        }
        if ($content -match $githubTokenPattern) {
            Add-Violation "Possible GitHub credential in: $normalized"
        }
        if ($content -match $awsKeyPattern) {
            Add-Violation "Possible AWS access key in: $normalized"
        }
        if ($content -match $secretAssignmentPattern) {
            Add-Violation "Possible embedded secret assignment in: $normalized"
        }
    }
}

$manifestPath = Join-Path $root 'release\manifest.json'
$sumsPath = Join-Path $root 'release\SHA256SUMS'
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
    Add-Violation 'Missing release/manifest.json.'
} else {
    try {
        $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
        if ($manifest.sourceDistribution -ne $false) {
            Add-Violation 'release/manifest.json must set sourceDistribution to false.'
        }
        if (@($manifest.platforms).Count -ne 1 -or @($manifest.platforms)[0] -ne 'linux/amd64') {
            Add-Violation 'release/manifest.json platforms must be exactly ["linux/amd64"].'
        }
        if ([string]$manifest.sha256 -notmatch '^[A-Fa-f0-9]{64}$') {
            Add-Violation 'release/manifest.json sha256 must contain exactly 64 hexadecimal characters.'
        }
        if ([long]$manifest.sizeBytes -le 0) {
            Add-Violation 'release/manifest.json sizeBytes must be positive.'
        }
        if ([string]$manifest.asset -ne $approvedArchivePath) {
            Add-Violation "release/manifest.json asset must be $approvedArchivePath."
        }
        if (-not ($tracked -contains [string]$manifest.asset)) {
            Add-Violation 'The approved compiled archive must be tracked so clone and pull include the complete trial.'
        } else {
            $archivePath = Join-Path $root ([string]$manifest.asset)
            $archive = Get-Item -LiteralPath $archivePath
            $archiveHash = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToUpperInvariant()
            if ($archive.Length -ne [long]$manifest.sizeBytes) {
                Add-Violation 'The tracked archive byte size does not match release/manifest.json.'
            }
            if ($archiveHash -ne ([string]$manifest.sha256).ToUpperInvariant()) {
                Add-Violation 'The tracked archive SHA-256 does not match release/manifest.json.'
            }
        }
        if (-not (Test-Path -LiteralPath $sumsPath -PathType Leaf)) {
            Add-Violation 'Missing release/SHA256SUMS.'
        } else {
            $sumLine = (Get-Content -LiteralPath $sumsPath -Raw).Trim()
            $expectedLine = "$(([string]$manifest.sha256).ToUpperInvariant())  $($manifest.asset)"
            if ($sumLine.ToUpperInvariant() -ne $expectedLine.ToUpperInvariant()) {
                Add-Violation 'release/SHA256SUMS does not match release/manifest.json.'
            }
        }
    } catch {
        Add-Violation "Invalid release manifest: $($_.Exception.Message)"
    }
}

if ($violations.Count -gt 0) {
    Write-Host 'FAIL: source-free portal policy violations were found.' -ForegroundColor Red
    foreach ($violation in $violations) {
        Write-Host " - $violation"
    }
    exit 1
}

Write-Host 'PASS: portal contains only approved source-free release materials.' -ForegroundColor Green
Write-Host "Tracked files: $($tracked.Count)"
exit 0
