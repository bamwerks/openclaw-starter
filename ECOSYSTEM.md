# OpenClaw Ecosystem

The BamWerks open source tools form a layered stack. Start with the foundation and add capabilities as your needs grow.

## The Stack

```mermaid
graph TD
    S[🚀 openclaw-starter
Foundation: pipeline · memory
Discord · git hooks · macOS setup]

    S --> H[🔒 openclaw-hooks
Runtime governance
Cost alerts · FORGE tracking
Sub-agent notifications]

    S --> P[🔑 openclaw-secrets-plugin
Secrets management
Tiered access · TOTP 2FA
OS keychain integration]

    S --> R[🔍 openclaw-search
Unlimited web search
Self-hosted SearXNG
No API keys · No rate limits]

    style S fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style H fill:#1a3a2a,stroke:#4ade80,color:#fff
    style P fill:#3a1a2a,stroke:#f472b6,color:#fff
    style R fill:#2a2a1a,stroke:#facc15,color:#fff
```

## When to add each layer

| Capability | Repo | Add when... | Install |
|---|---|---|---|
| **Foundation** | [openclaw-starter](https://github.com/bamwerks/openclaw-starter) | Always — start here | Fork this repo |
| **Runtime governance** | [openclaw-hooks](https://github.com/bamwerks/openclaw-hooks) | You want enforcement + observability at the session layer | `npm install -g openclaw-hooks` |
| **Secrets management** | [openclaw-secrets-plugin](https://github.com/bamwerks/openclaw-secrets-plugin) | You need tiered access control with TOTP approval for sensitive credentials | Follow plugin README |
| **Unlimited web search** | [openclaw-search](https://github.com/bamwerks/openclaw-search) | Your agents hit API rate limits or you want zero-cost web search | `docker compose up -d` |

## Progression

### Stage 1 — Solo agent
Fork `openclaw-starter`. Use the memory templates and LaunchDaemon setup.
Total time: ~1 hour.

### Stage 2 — Governance
Add `openclaw-hooks` for session cost alerts, FORGE phase tracking, and sub-agent notifications.
Total time: ~15 minutes.

### Stage 3 — Secrets
Add `openclaw-secrets-plugin` when you need to manage API keys, tokens, and credentials with audit trails and approval flows.
Total time: ~30 minutes.

### Stage 4 — Scale
Add `openclaw-search` when your agents need to do research without hitting rate limits.
Total time: ~15 minutes (Docker required).

## The multi-agent pipeline

When all layers are active, the daily pipeline looks like this:

```
Night (12 AM – 4:30 AM)
  └─ 40 agent reflections          ← starter pipeline templates
       └─ web search per agent      ← openclaw-search
       └─ secrets access            ← openclaw-secrets-plugin

Morning (4:45 AM – 5:30 AM)
  └─ 8 swarm syntheses             ← starter pipeline templates
       └─ Discord posts             ← starter discord patterns

6 AM
  └─ Executive brief               ← starter pipeline templates
       └─ Session enforcement       ← openclaw-hooks
```

## All repos

| Repo | Description | License | Status |
|---|---|---|---|
| [openclaw-starter](https://github.com/bamwerks/openclaw-starter) | This repo — production patterns | Apache-2.0 | Active |
| [openclaw-hooks](https://github.com/bamwerks/openclaw-hooks) | Runtime governance hooks | Apache-2.0 | Active |
| [openclaw-secrets-plugin](https://github.com/bamwerks/openclaw-secrets-plugin) | Tiered secrets management | Apache-2.0 | Active |
| [openclaw-search](https://github.com/bamwerks/openclaw-search) | Local SearXNG web search | MIT | Active |
