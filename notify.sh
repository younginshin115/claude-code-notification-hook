#!/bin/bash

# Load environment variables from .env file
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/.env" ]; then
    export $(grep -v '^#' "$SCRIPT_DIR/.env" | xargs)
fi

# Check if webhook URL is set
if [ -z "$GOOGLE_CHAT_WEBHOOK_URL" ] || [ "$GOOGLE_CHAT_WEBHOOK_URL" = "YOUR_WEBHOOK_URL_HERE" ]; then
    exit 0
fi

# Debounce: skip if last notification was within NOTIFICATION_DEBOUNCE seconds (default: 60)
DEBOUNCE_SECONDS="${NOTIFICATION_DEBOUNCE:-60}"
LOCK_FILE="/tmp/claude-notify.lock"

if [ -f "$LOCK_FILE" ]; then
    LAST_TIME=$(cat "$LOCK_FILE")
    CURRENT_TIME=$(date +%s)
    DIFF=$((CURRENT_TIME - LAST_TIME))
    if [ "$DIFF" -lt "$DEBOUNCE_SECONDS" ]; then
        exit 0
    fi
fi

# Update lock file with current timestamp
date +%s > "$LOCK_FILE"

# Get current timestamp
TZ_SETTING="${NOTIFICATION_TZ:-Asia/Seoul}"
TIMESTAMP=$(TZ="$TZ_SETTING" date '+%Y-%m-%d %H:%M:%S')

# Get current project folder name
PROJECT_NAME=$(basename "$(pwd)")

# Set message based on language
LANG="${NOTIFICATION_LANG:-ko}"
if [ "$LANG" = "en" ]; then
    TITLE="Claude Code Waiting for Input"
    PROJECT_LABEL="Project"
    MESSAGE="Selection or input is required."
    TIME_LABEL="Time"
else
    TITLE="Claude Code 입력 대기 중"
    PROJECT_LABEL="프로젝트"
    MESSAGE="선택 또는 입력이 필요합니다."
    TIME_LABEL="시간"
fi

# Send message to Google Chat
curl -s -X POST -H 'Content-Type: application/json' \
    -d "{\"text\": \"💬 *$TITLE*\n$PROJECT_LABEL: $PROJECT_NAME\n$MESSAGE\n$TIME_LABEL: $TIMESTAMP\"}" \
    "$GOOGLE_CHAT_WEBHOOK_URL" > /dev/null 2>&1

exit 0
