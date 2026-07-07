# Discord Webhook Patterns

## Basic Post

The simplest pattern — post plain text to a channel:

```bash
curl -s -X POST "${DISCORD_WEBHOOK_URL}" \
  -H "Content-Type: application/json" \
  -d "{\"content\": \"Your message here\"}"
```

Always use environment variables for webhook URLs:
```bash
# In shell / cron:
export DISCORD_WEBHOOK_OPS="https://discord.com/api/webhooks/{WEBHOOK_ID}/{WEBHOOK_TOKEN}"

# In openclaw.json (reference env var, don't hardcode):
# "webhookUrl": "${DISCORD_WEBHOOK_OPS}"
```

## Structured Agent Post

Agents use a consistent format for easy scanning:

```bash
post_to_discord() {
  local webhook_url="$1"
  local message="$2"
  
  # Escape quotes in message for JSON
  local escaped=$(echo "$message" | sed 's/"/\\"/g' | sed ':a;N;$!ba;s/\n/\\n/g')
  
  curl -s -X POST "$webhook_url" \
    -H "Content-Type: application/json" \
    -d "{\"content\": \"$escaped\"}" \
    --max-time 10 \
    --retry 2
}

# Usage:
MESSAGE="📋 {AGENT_NAME} — $(date +%Y-%m-%d)
━━━━━━━━━━━━━━━━━━━━
🔴 Concerns: 1
🟡 Opportunities: 2
✅ Recommendations: 1
Status: OK"

post_to_discord "${DISCORD_WEBHOOK_OPS}" "$MESSAGE"
```

## Embed Format (Richer Posts)

For Tier 2/3 syntheses, use Discord embeds for better formatting:

```bash
curl -s -X POST "${DISCORD_WEBHOOK_URL}" \
  -H "Content-Type: application/json" \
  -d '{
    "embeds": [{
      "title": "{SWARM_NAME} Synthesis — '"$(date +%Y-%m-%d)"'",
      "color": 5814783,
      "fields": [
        {
          "name": "📊 Coverage",
          "value": "5/5 agents reporting",
          "inline": true
        },
        {
          "name": "🔴 Concerns",
          "value": "2 elevated",
          "inline": true
        },
        {
          "name": "Top Priority",
          "value": "Description of the most important item",
          "inline": false
        }
      ],
      "footer": {
        "text": "OpenClaw Pipeline • Tier 2"
      }
    }]
  }'
```

Color codes:
- 🔴 Red (urgent): `15158332`
- 🟡 Yellow (caution): `16776960`
- 🟢 Green (ok): `5763719`
- 🔵 Blue (info): `5814783`

## Reading Channel History (Bot Token Required)

To read Discord channel history for Tier 2/3 synthesis, you need a bot token:

```bash
# Read last 10 messages from a channel
read_discord_channel() {
  local channel_id="$1"
  local bot_token="${DISCORD_BOT_TOKEN}"  # env var
  local limit="${2:-10}"
  
  curl -s "https://discord.com/api/v10/channels/${channel_id}/messages?limit=${limit}" \
    -H "Authorization: Bot ${bot_token}" \
    -H "Content-Type: application/json"
}

# Usage (returns JSON):
read_discord_channel "{CHANNEL_ID}" 5
```

Parse the JSON to extract message content for synthesis:
```bash
read_discord_channel "{CHANNEL_ID}" 5 | \
  python3 -c "
import json, sys
messages = json.load(sys.stdin)
for m in reversed(messages):
    print(f'{m[\"timestamp\"][:10]}: {m[\"content\"][:200]}')
"
```

## Error Handling

Always check the response code:

```bash
response=$(curl -s -o /dev/null -w "%{http_code}" -X POST "${DISCORD_WEBHOOK_URL}" \
  -H "Content-Type: application/json" \
  -d "{\"content\": \"$message\"}")

if [[ "$response" != "204" ]]; then
  echo "Discord post failed with HTTP $response" >&2
  # Don't fail the pipeline — log and continue
fi
```

Common status codes:
- `204` — Success
- `400` — Bad request (check your JSON)
- `401` — Unauthorized (check webhook URL)
- `429` — Rate limited (slow down)
- `404` — Webhook deleted or invalid

## Rate Limits

Discord allows ~30 requests per minute per webhook. For large swarms:
- Stagger webhook posts by 2–3 seconds between agents
- Consider batching multiple agents into one post
- If you hit 429, retry after `retry_after` seconds from the response

```bash
# Polite posting with delay
sleep 2
curl -s -X POST "${DISCORD_WEBHOOK_URL}" ...
```
