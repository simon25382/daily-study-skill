#!/bin/bash
# run-daily-study.sh
# For macOS/Linux crontab usage

LOG_DIR="$HOME/.claude/logs"
LOG_FILE="$LOG_DIR/daily-study.log"
mkdir -p "$LOG_DIR"

echo "" >> "$LOG_FILE"
echo "=== Run started at $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG_FILE"

claude -p "/daily-study" --allowedTools "WebSearch,Bash,Write" 2>&1 | tee -a "$LOG_FILE"

echo "=== Run finished at $(date '+%Y-%m-%d %H:%M:%S') (exit code: $?) ===" >> "$LOG_FILE"
