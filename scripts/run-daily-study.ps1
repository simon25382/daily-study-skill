# run-daily-study.ps1
# Triggered by Windows Task Scheduler
# Runs Claude Code with the daily-study skill non-interactively

$logDir = "$env:USERPROFILE\.claude\logs"
$logFile = "$logDir\daily-study.log"

if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

$env:PATH += ";$env:APPDATA\npm"

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $logFile -Value "`n=== Run started at $timestamp ==="

claude -p "/daily-study" --allowedTools "WebSearch,Bash,Write" 2>&1 | Tee-Object -FilePath $logFile -Append

$exitCode = $LASTEXITCODE
$endTimestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $logFile -Value "=== Run finished at $endTimestamp (exit code: $exitCode) ==="
