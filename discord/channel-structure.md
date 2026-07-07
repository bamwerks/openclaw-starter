# Discord Channel Structure for Agent Swarms

## Recommended Server Layout

```
📁 AGENTS — System
   #agent-status          Agent health, pipeline status, errors
   #agent-alerts          High-priority alerts requiring human attention
   #morning-brief         Daily executive brief (Tier 3 output)

📁 SWARMS — {SWARM_NAME}  (one category per swarm)
   #{swarm}-reports       Daily synthesis from the swarm lead
   #{swarm}-alerts        Swarm-specific urgent alerts

📁 OPS
   #deployments           Deployment notifications
   #incidents             Active and resolved incidents
   #monitoring            Automated health checks

📁 ARCHIVE
   #daily-archive         Old syntheses (auto-archived after 30 days)
```

## Minimum Setup (Small Deployment)

If you're running 1–5 agents, you don't need the full structure. Start with:

```
#agent-reports     (all swarms post here)
#agent-alerts      (urgent items)
#morning-brief     (daily executive summary)
```

Expand to per-swarm channels when:
- You have 2+ swarms with distinct domains
- A single #agent-reports channel becomes hard to read
- You want per-swarm permissions (e.g., only security team sees #security-reports)

## Per-Swarm Channel Conventions

Each swarm channel follows the same conventions:
- **Pinned message:** Swarm roster, agent names, domains covered
- **Post format:** Structured synthesis with emoji status indicators
- **Frequency:** Once per day (Tier 2) plus urgent alerts as needed
- **Thread usage:** Long Concerns go in threads, not inline

## Roles

Recommended Discord roles:

| Role | Description | Who has it |
|---|---|---|
| `@agent-ops` | Sees all agent channels | Agents + admins |
| `@swarm-{name}` | Sees that swarm's channels | Swarm members + leads |
| `@humans` | Sees #morning-brief + #alerts | Humans only |
| `@admin` | All channels | Server admins |

## Bot Permissions

If using a bot for read access (Tier 2/3 synthesis from Discord):

Required permissions:
- `Read Messages/View Channels`
- `Read Message History`
- `Send Messages` (for posting syntheses)
- `Embed Links` (for formatted posts)

Do NOT grant:
- `Administrator`
- `Manage Server`
- `Manage Channels`
- `Kick/Ban Members`

## Webhook Naming Convention

Name webhooks consistently for easy management:

```
{org}-{swarm}-{purpose}
# Examples:
myorg-ops-reporter
myorg-security-alerts
myorg-brief-poster
```

This makes it easy to identify and rotate specific webhooks without disrupting others.
