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

# Get current timestamp
TZ_SETTING="${NOTIFICATION_TZ:-Asia/Seoul}"
TIMESTAMP=$(TZ="$TZ_SETTING" date '+%Y-%m-%d %H:%M:%S')

# Get current project folder name
PROJECT_NAME=$(basename "$(pwd)")

# Set message based on language
LANG="${NOTIFICATION_LANG:-ko}"
if [ "$LANG" = "en" ]; then
    TITLE="Claude Code Task Complete"
    PROJECT_LABEL="Project"
    TIME_LABEL="Time"
else
    TITLE="Claude Code 작업 완료"
    PROJECT_LABEL="프로젝트"
    TIME_LABEL="시간"
fi

# Send message to Google Chat
curl -s -X POST -H 'Content-Type: application/json' \
    -d "{\"text\": \"✅ *$TITLE*\n$PROJECT_LABEL: $PROJECT_NAME\n$TIME_LABEL: $TIMESTAMP\"}" \
    "$GOOGLE_CHAT_WEBHOOK_URL" > /dev/null 2>&1

exit 0
