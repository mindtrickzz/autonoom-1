# AUTONOOM-1 Windows PowerShell Runner
# Draait elke 15 minuten een iteratie met Gemini CLI zolang PASS niet in log.md staat.
param(
    [int]$IntervalSeconds = 900,
    [int]$MaxIterations = 2880
)

$ErrorActionPreference = "Stop"
$PromptPath = Join-Path $PSScriptRoot "prompt.txt"
$LogPath = Join-Path $PSScriptRoot "log.md"

for ($i = 1; $i -le $MaxIterations; $i++) {
    $CheckPass = Join-Path $PSScriptRoot "check-pass.ps1"
    if (Test-Path $CheckPass) {
        try { & $CheckPass } catch { Write-Warning "On-chain check overgeslagen: $_" }
    }
    if ((Test-Path (Join-Path $PSScriptRoot "verdict.md")) -or ((Test-Path $LogPath) -and (Select-String -Path $LogPath -Pattern "\bPASS\b" -Quiet))) {
        Write-Host "[AUTONOOM-1] PASS bereikt. Loop gestopt."
        break
    }

    $prompt = Get-Content -Path $PromptPath -Raw
    Write-Host "[AUTONOOM-1] Iteratie $i - $(Get-Date -Format o)"
    & gemini -p $prompt
    Start-Sleep -Seconds $IntervalSeconds
}
