# Check live Litecoin mainnet balance for AUTONOOM-1 PASS criterion
$ErrorActionPreference = "Stop"
$Address = "LSujZ8mn8mCH9aabsMNLZgj3D9GC8z82zM"
$ApiUrl = "https://litecoinspace.org/api/address/$Address"
$data = Invoke-RestMethod -Uri $ApiUrl -TimeoutSec 15
$confirmed = [int64]$data.chain_stats.funded_txo_sum
$mempool = [int64]$data.mempool_stats.funded_txo_sum
$totalSats = $confirmed + $mempool
$totalLtc = [math]::Round($totalSats / 100000000, 8)
Write-Output "ADDRESS=$Address"
Write-Output "CONFIRMED_SATS=$confirmed MEMPOOL_SATS=$mempool TOTAL_LTC=$totalLtc"
if ($totalSats -gt 0) {
    Write-Output "STATUS=PASS"
    $verdict = "PASS - On-chain LTC payment verified at $(Get-Date -Format o): $totalLtc LTC received on $Address (https://litecoinspace.org/address/$Address)"
    Set-Content -Path (Join-Path $PSScriptRoot "verdict.md") -Value $verdict -Encoding UTF8
} else {
    Write-Output "STATUS=PENDING (0 LTC)"
}
