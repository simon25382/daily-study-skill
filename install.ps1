# install.ps1 — Daily Study Skill Installer for Windows
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1

Write-Host ""
Write-Host "=== Daily Study Skill Installer ===" -ForegroundColor Cyan
Write-Host ""

$skillDir = "$env:USERPROFILE\.agents\skills\daily-study"
$scriptsDir = "$env:USERPROFILE\.claude\scripts"
$credsDir = "$env:USERPROFILE\.gmail-mcp"
$logsDir = "$env:USERPROFILE\.claude\logs"
$sourceDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# Step 1: Create directories
Write-Host "[1/5] Creating directories..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $skillDir -Force | Out-Null
New-Item -ItemType Directory -Path $scriptsDir -Force | Out-Null
New-Item -ItemType Directory -Path $credsDir -Force | Out-Null
New-Item -ItemType Directory -Path $logsDir -Force | Out-Null

# Step 2: Copy files
Write-Host "[2/5] Copying skill files..." -ForegroundColor Yellow
Copy-Item "$sourceDir\SKILL.md" "$skillDir\SKILL.md" -Force
Copy-Item "$sourceDir\scripts\send-gmail.js" "$scriptsDir\send-gmail.js" -Force
Copy-Item "$sourceDir\scripts\gmail-auth.js" "$scriptsDir\gmail-auth.js" -Force
Copy-Item "$sourceDir\scripts\run-daily-study.ps1" "$scriptsDir\run-daily-study.ps1" -Force

# Step 3: Check for Node.js
Write-Host "[3/5] Checking prerequisites..." -ForegroundColor Yellow
$nodeVersion = node --version 2>$null
if (-not $nodeVersion) {
    Write-Host "  ERROR: Node.js not found. Please install from https://nodejs.org/" -ForegroundColor Red
    exit 1
}
Write-Host "  Node.js: $nodeVersion" -ForegroundColor Green

$claudeVersion = claude --version 2>$null
if (-not $claudeVersion) {
    Write-Host "  WARNING: Claude Code CLI not found." -ForegroundColor Yellow
    Write-Host "  Install: npm install -g @anthropic-ai/claude-code" -ForegroundColor Yellow
} else {
    Write-Host "  Claude Code: $claudeVersion" -ForegroundColor Green
}

# Step 4: Gmail OAuth setup
Write-Host "[4/5] Gmail OAuth setup..." -ForegroundColor Yellow
if (Test-Path "$credsDir\token.json") {
    Write-Host "  Token already exists. Skipping OAuth." -ForegroundColor Green
} elseif (Test-Path "$credsDir\gcp-oauth.keys.json") {
    Write-Host "  OAuth credentials found. Starting authorization..." -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  A URL will appear below. Copy it into your browser to authorize Gmail." -ForegroundColor White
    Write-Host ""
    node "$scriptsDir\gmail-auth.js"
} else {
    Write-Host ""
    Write-Host "  Gmail OAuth credentials not found." -ForegroundColor Yellow
    Write-Host "  To enable email sending, follow these steps:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  1. Go to https://console.cloud.google.com" -ForegroundColor White
    Write-Host "  2. Create project -> Enable Gmail API" -ForegroundColor White
    Write-Host "  3. Create OAuth 2.0 Client ID (Desktop App)" -ForegroundColor White
    Write-Host "  4. Download JSON, rename to: gcp-oauth.keys.json" -ForegroundColor White
    Write-Host "  5. Place at: $credsDir\gcp-oauth.keys.json" -ForegroundColor White
    Write-Host "  6. Run: node $scriptsDir\gmail-auth.js" -ForegroundColor White
    Write-Host ""
}

# Step 5: Done
Write-Host "[5/5] Installation complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Usage:" -ForegroundColor Cyan
Write-Host "  In Claude Code, type: /daily-study" -ForegroundColor White
Write-Host ""
Write-Host "Files installed:" -ForegroundColor Cyan
Write-Host "  Skill:   $skillDir\SKILL.md" -ForegroundColor Gray
Write-Host "  Scripts:  $scriptsDir\send-gmail.js" -ForegroundColor Gray
Write-Host "  Scripts:  $scriptsDir\gmail-auth.js" -ForegroundColor Gray
Write-Host "  Scripts:  $scriptsDir\run-daily-study.ps1" -ForegroundColor Gray
Write-Host ""
