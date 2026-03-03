#!/bin/bash
# install.sh — Daily Study Skill Installer for macOS/Linux
# Usage: bash install.sh

echo ""
echo "=== Daily Study Skill Installer ==="
echo ""

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$HOME/.agents/skills/daily-study"
SCRIPTS_DIR="$HOME/.claude/scripts"
CREDS_DIR="$HOME/.gmail-mcp"
LOGS_DIR="$HOME/.claude/logs"

# Step 1: Create directories
echo "[1/5] Creating directories..."
mkdir -p "$SKILL_DIR" "$SCRIPTS_DIR" "$CREDS_DIR" "$LOGS_DIR"

# Step 2: Copy files
echo "[2/5] Copying skill files..."
cp "$SCRIPT_DIR/SKILL.md" "$SKILL_DIR/SKILL.md"
cp "$SCRIPT_DIR/scripts/send-gmail.js" "$SCRIPTS_DIR/send-gmail.js"
cp "$SCRIPT_DIR/scripts/gmail-auth.js" "$SCRIPTS_DIR/gmail-auth.js"
cp "$SCRIPT_DIR/scripts/run-daily-study.sh" "$SCRIPTS_DIR/run-daily-study.sh"
chmod +x "$SCRIPTS_DIR/run-daily-study.sh"

# Step 3: Check prerequisites
echo "[3/5] Checking prerequisites..."
if command -v node &> /dev/null; then
    echo "  Node.js: $(node --version)"
else
    echo "  ERROR: Node.js not found. Install from https://nodejs.org/"
    exit 1
fi

if command -v claude &> /dev/null; then
    echo "  Claude Code: $(claude --version 2>/dev/null)"
else
    echo "  WARNING: Claude Code CLI not found."
    echo "  Install: npm install -g @anthropic-ai/claude-code"
fi

# Step 4: Gmail OAuth setup
echo "[4/5] Gmail OAuth setup..."
if [ -f "$CREDS_DIR/token.json" ]; then
    echo "  Token already exists. Skipping OAuth."
elif [ -f "$CREDS_DIR/gcp-oauth.keys.json" ]; then
    echo "  OAuth credentials found. Starting authorization..."
    echo "  A URL will appear below. Copy it into your browser."
    echo ""
    node "$SCRIPTS_DIR/gmail-auth.js"
else
    echo ""
    echo "  Gmail OAuth credentials not found."
    echo "  To enable email sending:"
    echo ""
    echo "  1. Go to https://console.cloud.google.com"
    echo "  2. Create project -> Enable Gmail API"
    echo "  3. Create OAuth 2.0 Client ID (Desktop App)"
    echo "  4. Download JSON, rename to: gcp-oauth.keys.json"
    echo "  5. Place at: $CREDS_DIR/gcp-oauth.keys.json"
    echo "  6. Run: node $SCRIPTS_DIR/gmail-auth.js"
    echo ""
fi

# Step 5: Done
echo "[5/5] Installation complete!"
echo ""
echo "Usage:"
echo "  In Claude Code, type: /daily-study"
echo ""
