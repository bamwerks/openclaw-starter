# Discord Integration

Discord is the real-time communication layer for agent swarms. Each swarm gets its own channel. The executive brief has its own channel. Agents post via webhooks — no bot required for basic operation.

## Why Discord?

- Persistent history that survives agent restarts
- Human-readable monitoring without log access
- Natural aggregation point for swarm synthesis
- Webhook-based posting requires no bot token for write operations
- Easy to set up per-environment channels

## Setup Overview

1. Create a Discord server (or use an existing one)
2. Create channels per the structure in `channel-structure.md`
3. Create webhooks for each channel agents need to post to
4. Set webhook URLs as environment variables (never hardcode them)
5. Configure your agents to use `$DISCORD_WEBHOOK_{CHANNEL_NAME}`

## Webhook vs Bot

| | Webhook | Bot |
|---|---|---|
| Write access | ✅ Easy setup | Requires token + permissions |
| Read access | ❌ Not possible | ✅ Full access |
| Identity | Fixed name per webhook | Bot identity |
| Best for | Agent posting | Tier 2/3 reading + posting |

For a full pipeline (Tier 2/3 reads Discord channel history), you need a bot token with read permissions. See `webhook-pattern.md` for the read pattern.

## Quick Setup

```bash
# 1. In Discord: Server Settings → Integrations → Webhooks → New Webhook
# 2. Set the channel, copy the webhook URL
# 3. Add to your environment:
export DISCORD_WEBHOOK_OPS="https://discord.com/api/webhooks/{WEBHOOK_ID}/{WEBHOOK_TOKEN}"
export DISCORD_WEBHOOK_SECURITY="https://discord.com/api/webhooks/{WEBHOOK_ID}/{WEBHOOK_TOKEN}"
export DISCORD_WEBHOOK_BRIEF="https://discord.com/api/webhooks/{WEBHOOK_ID}/{WEBHOOK_TOKEN}"

# 4. Test:
curl -s -X POST "$DISCORD_WEBHOOK_OPS" \
  -H "Content-Type: application/json" \
  -d '{"content": "✅ Webhook configured successfully"}'
```

## Security Notes

- Webhook URLs are secrets. Treat them like passwords.
- Store in your secrets manager, not in code or config files
- Rotate webhooks if they're ever exposed
- Restrict webhook permissions to the minimum needed (post only, no mentions @everyone)
