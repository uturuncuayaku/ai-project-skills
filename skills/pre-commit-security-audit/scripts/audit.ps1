<#
.SYNOPSIS
    Universal Pre-Commit Security Audit (Windows PowerShell equivalent of audit.sh).
.DESCRIPTION
    Checks staged Git changes for:
      1. Direct commits to protected branches (main / master)
      2. Staged private key files (.pem, .key, .pkcs12, .pfx, id_rsa)
      3. High-entropy secret patterns in staged text/config/doc files
      4. Unpinned 0.0.0.0: listening ports in staged Docker/Compose files
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'

$Pass = 0
$Fail = 0

function Write-Check {
    param(
        [string]$Label,
        [bool]$Ok,
        [string]$Detail = ''
    )

    if ($Ok) {
        Write-Host "  [PASS] $Label" -ForegroundColor Green
        $script:Pass++
    } else {
        Write-Host "  [FAIL] $Label" -ForegroundColor Red
        if ($Detail) {
            Write-Host "         -> $Detail" -ForegroundColor Yellow
        }
        $script:Fail++
    }
}

Write-Host ""
Write-Host "========================================"
Write-Host "   Pre-Commit Security Audit (Windows)"
Write-Host "========================================"
Write-Host ""

# 1. Protected branch check
$Branch = (git branch --show-current 2>$null)
if (-not $Branch) { $Branch = 'unknown' }
if ($Branch -eq 'main' -or $Branch -eq 'master') {
    Write-Check -Label "Not on protected branch ($Branch)" -Ok $false -Detail 'Create and work on a feature branch instead.'
} else {
    Write-Check -Label "Not on protected branch (active: $Branch)" -Ok $true
}

# 2. Private key files staged
$StagedFiles = @(git diff --cached --name-only 2>$null | Where-Object { $_ })
$KeyFiles = @($StagedFiles | Where-Object { $_ -match '(?i)(\.(pem|key|pkcs12|pfx)$|(^|/)id_rsa$)' })
if ($KeyFiles.Count -gt 0) {
    Write-Check -Label 'No private key files staged' -Ok $false -Detail ("Staged key files: " + ($KeyFiles -join ', '))
} else {
    Write-Check -Label 'No private key files staged' -Ok $true
}

# 3. High-entropy secret strings in staged docs/config/env files
$StagedDocs = @($StagedFiles | Where-Object { $_ -match '(?i)\.(md|txt|env|json|ya?ml)$' })
$SecretPattern = '(?i)(client.?secret|password|api.?key|bearer.?token)\s*[:=]\s*["'']?[A-Za-z0-9+/=_-]{20,}'
$SecretLeak = $false
foreach ($f in $StagedDocs) {
    $content = (git show ":$f" 2>$null) -join "`n"
    if ($content -match $SecretPattern) {
        $SecretLeak = $true
        Write-Check -Label "No leaked secrets in $f" -Ok $false -Detail 'Possible high-entropy credential detected.'
    }
}
if (-not $SecretLeak -and $StagedDocs.Count -gt 0) {
    Write-Check -Label 'No high-entropy secrets in staged docs/config' -Ok $true
}

# 4. Unpinned 0.0.0.0 listening ports in staged container configs
$ContainerFiles = @($StagedFiles | Where-Object { $_ -match '(?i)(docker-compose|compose\.ya?ml|dockerfile)' })
$UnpinnedFound = $false
foreach ($f in $ContainerFiles) {
    $content = (git show ":$f" 2>$null) -join "`n"
    if ($content -match '0\.0\.0\.0:\d+') {
        $UnpinnedFound = $true
        Write-Check -Label "No unpinned 0.0.0.0 ports in $f" -Ok $false -Detail 'Bind local services to 127.0.0.1:<port> instead.'
    }
}
if (-not $UnpinnedFound -and $ContainerFiles.Count -gt 0) {
    Write-Check -Label 'No unpinned 0.0.0.0 ports in container configs' -Ok $true
}

Write-Host ""
Write-Host "----------------------------------------"
Write-Host "  Results: $Pass passed, $Fail failed"
Write-Host "----------------------------------------"

if ($Fail -gt 0) {
    Write-Host "`n  AUDIT FAILED -- Resolve issues before committing.`n" -ForegroundColor Red
    exit 1
} else {
    Write-Host "`n  ALL CHECKS PASSED`n" -ForegroundColor Green
    exit 0
}
