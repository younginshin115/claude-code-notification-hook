# Claude Code Google Chat Notification Hooks

Send notifications to Google Chat when Claude Code completes a task or requires user input.

## Installation

Copy the hook files into your project's `.claude/hooks/` directory:

```bash
# From your project root
mkdir -p .claude/hooks
curl -sL https://raw.githubusercontent.com/younginshin115/claude-code-notification-hook/main/notify-complete.sh -o .claude/hooks/notify-complete.sh
curl -sL https://raw.githubusercontent.com/younginshin115/claude-code-notification-hook/main/notify.sh -o .claude/hooks/notify.sh
curl -sL https://raw.githubusercontent.com/younginshin115/claude-code-notification-hook/main/.env.example -o .claude/hooks/.env.example
chmod +x .claude/hooks/notify-complete.sh .claude/hooks/notify.sh
```

Then add the hooks to your `.claude/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/path/to/project/.claude/hooks/notify-complete.sh"
          }
        ]
      }
    ],
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/path/to/project/.claude/hooks/notify.sh"
          }
        ]
      }
    ]
  }
}
```

## Setup

1. **Create a Google Chat Webhook**
   - Open Google Chat and select a Space
   - Go to Space settings > Apps & integrations > Add Webhooks
   - Copy the webhook URL

2. **Configure Environment**
   ```bash
   cp .claude/hooks/.env.example .claude/hooks/.env
   # Edit .env and paste your webhook URL
   ```

3. **Verify Setup**
   ```bash
   .claude/hooks/notify-complete.sh
   # Check Google Chat for the test message
   ```

## Configuration

Edit `.env` to customize:

| Variable | Description | Default |
|----------|-------------|---------|
| `GOOGLE_CHAT_WEBHOOK_URL` | Google Chat webhook URL | (required) |
| `NOTIFICATION_LANG` | `ko` (Korean) or `en` (English) | `ko` |
| `NOTIFICATION_TZ` | Timezone (e.g., `Asia/Seoul`, `UTC`) | `Asia/Seoul` |
| `NOTIFICATION_DEBOUNCE` | Seconds to skip duplicate notifications | `60` |

## Notifications

| Script | Trigger | Message |
|--------|---------|---------|
| `notify-complete.sh` | Task finished | ✅ Task Complete |
| `notify.sh` | User input required | 💬 Waiting for Input |

## Debounce

The `notify.sh` script has a built-in debounce feature:
- First notification is sent immediately
- Subsequent notifications within `NOTIFICATION_DEBOUNCE` seconds are skipped
- Set `NOTIFICATION_DEBOUNCE=0` for immediate notifications every time

## Known Issue: VSCode Native UI

`Notification` and `PermissionRequest` hooks do not fire in VSCode Native UI mode due to missing subtype handlers in the extension. Other hooks (Stop, PreToolUse, PostToolUse, etc.) work normally. See [anthropics/claude-code#8985](https://github.com/anthropics/claude-code/issues/8985) for details.

**Workaround:** Use terminal mode (`claude` in VS Code integrated terminal) for full hook support.
