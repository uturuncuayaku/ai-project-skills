<#
.SYNOPSIS
  Fail-fast subprocess wrapper for headless agents (PowerShell 5.1 & 7+).
.EXAMPLE
  run-bounded.ps1 -Timeout 30 -Grace 5 -- git status
#>
param(
    [int]$Timeout = 30,
    [int]$Grace = 5, [Parameter(ValueFromRemainingArguments =$true)]
    [string[]]$Command
)

if ($Command -and$Command[0] -eq "--") {
    $Command = $Command[1..($Command.Length - 1)]
}

if (-not $Command -or$Command.Length -eq 0) {
    [Console]::Error.WriteLine("Usage: run-bounded.ps1 [-Timeout sec] [-Grace sec] -- <command> [args...]")
    exit 2
}

$exe =$Command[0]
$argsList = if ($Command.Length -gt 1) { $Command[1..($Command.Length - 1)] } else { @() }

# Properly quote arguments for ProcessStartInfo.Arguments
$escapedArgs = ($argsList | ForEach-Object {
    if ($_ -match '[\s"]') { '"' + ($_ -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"' }
    else { $_ }
}) -join ' '

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName =$exe
$psi.Arguments =$escapedArgs
$psi.UseShellExecute =$false
$psi.RedirectStandardInput =$true
$psi.RedirectStandardOutput =$false
$psi.RedirectStandardError =$false

# Enforce non-interactive, fail-fast contracts without polluting the caller's shell
$psi.EnvironmentVariables["GIT_TERMINAL_PROMPT"] = "0"
$psi.EnvironmentVariables["GIT_NO_LAZY_FETCH"] = "1"
$psi.EnvironmentVariables["GIT_HTTP_LOW_SPEED_LIMIT"] = "1000"
$psi.EnvironmentVariables["GIT_HTTP_LOW_SPEED_TIME"] = "15"
$psi.EnvironmentVariables["CI"] = "true"
$psi.EnvironmentVariables["PAGER"] = "cat"

$proc = New-Object System.Diagnostics.Process
$proc.StartInfo =$psi

try {
    [void]$proc.Start()
} catch {
    [Console]::Error.WriteLine("[RUN-BOUNDED] Failed to start '$exe': $($_.Exception.Message)")
    exit 127
}

# Sever stdin immediately so any interactive prompt receives EOF
$proc.StandardInput.Close()

if ($proc.WaitForExit($Timeout * 1000)) {
    exit $proc.ExitCode
}

# Stage 1: Graceful tree termination
$pidToKill =$proc.Id
& taskkill /PID $pidToKill /T *>$null

if ($proc.WaitForExit($Grace * 1000)) {
    [Console]::Error.WriteLine("`n[RUN-BOUNDED] TIMEOUT after ${Timeout}s — terminated gracefully (exit 124). Command: $($Command -join ' ')")
    exit 124
}

# Stage 2: Forced tree termination
& taskkill /PID $pidToKill /T /F *> $null
$proc.WaitForExit()
[Console]::Error.WriteLine("`n[RUN-BOUNDED] TIMEOUT after ${Timeout}s — force-killed after${Grace}s grace (exit 137). Command: $($Command -join ' ')")
exit 137
