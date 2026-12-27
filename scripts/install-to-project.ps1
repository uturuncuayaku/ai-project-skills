<#
.SYNOPSIS
    Injects universal AI skills and rules into a target project repository (Windows equivalent of install-to-project.sh).
.DESCRIPTION
    Creates .agents\skills and .agents\rules inside the target project and copies
    universal skills and rules from this hub. Existing files are preserved by default
    unless -Force is specified, so project-specific skills and rules are not overwritten.
.PARAMETER TargetDir
    Path to the target project root directory.
.PARAMETER Force
    Overwrite existing files with the same name in .agents\skills and .agents\rules.
.EXAMPLE
    .\scripts\install-to-project.ps1 -TargetDir "C:\Users\andres-t\Documents\MyProject"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$TargetDir,

    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -Path $TargetDir -PathType Container)) {
    Write-Error "Target directory does not exist: $TargetDir"
    exit 1
}

$ResolvedTarget = (Resolve-Path -Path $TargetDir).Path
$SourceDir = Split-Path -Parent $PSScriptRoot
$SkillsSrc = Join-Path $SourceDir 'skills'
$RulesSrc = Join-Path $SourceDir 'rules'

$SkillsDst = Join-Path $ResolvedTarget '.agents\skills'
$RulesDst = Join-Path $ResolvedTarget '.agents\rules'

Write-Host "Installing AI Project Skills into: $ResolvedTarget"

New-Item -ItemType Directory -Path $SkillsDst -Force | Out-Null
New-Item -ItemType Directory -Path $RulesDst -Force | Out-Null

# Copy skills
Get-ChildItem -Path $SkillsSrc -Directory | ForEach-Object {
    $dest = Join-Path $SkillsDst $_.Name
    if ((Test-Path -Path $dest) -and -not $Force) {
        Write-Host "  SKIP skill (already exists): $($_.Name)" -ForegroundColor Yellow
    } else {
        Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
        Write-Host "  INSTALLED skill: $($_.Name)" -ForegroundColor Green
    }
}

# Copy rules
Get-ChildItem -Path $RulesSrc -File | ForEach-Object {
    $dest = Join-Path $RulesDst $_.Name
    if ((Test-Path -Path $dest) -and -not $Force) {
        Write-Host "  SKIP rule (already exists, merge manually or use -Force): $($_.Name)" -ForegroundColor Yellow
    } else {
        Copy-Item -Path $_.FullName -Destination $dest -Force
        Write-Host "  INSTALLED rule: $($_.Name)" -ForegroundColor Green
    }
}

Write-Host "Done. Skills and rules installed under $ResolvedTarget\.agents\" -ForegroundColor Cyan
