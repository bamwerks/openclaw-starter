# OpenClaw Starter — Production patterns for running AI agent swarms at scale

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![OpenClaw Compatible](https://img.shields.io/badge/OpenClaw-compatible-blue)](https://github.com/openclaw/openclaw)
[![Works with openclaw-hooks](https://img.shields.io/badge/addon-openclaw--hooks-green)](https://github.com/bamwerks/openclaw-hooks)
[![Works with openclaw-search](https://img.shields.io/badge/addon-openclaw--search-yellow)](https://github.com/bamwerks/openclaw-search)


A "fork this and adapt it" reference implementation for running [OpenClaw](https://openclaw.ai) in production with multiple agents, structured memory, a daily intelligence pipeline, and governance controls.

This is not a package. It's a pattern library — copy what you need, adapt it, and make it yours.

---

## What's Included

| Directory | Purpose |
|---|---|
| [`pipeline/`](./pipeline/) | Daily reflection → synthesis → executive brief pipeline |
| [`memory/`](./memory/) | Long-term memory architecture, templates, and schema |
| [`discord/`](./discord/) | Discord server structure and webhook integration patterns |
| [`git-hooks/`](./git-hooks/) | FORGE-style governance hooks for all repos |
| [`macos/`](./macos/) | Run OpenClaw as a persistent macOS system service |
| [`docs/`](./docs/) | Architecture, agent design patterns, and scaling guide |

---

## Optional Capabilities

`openclaw-starter` works standalone. Add these as your needs grow:

| Repo | Adds | Install |
|---|---|---|
| [openclaw-hooks](https://github.com/bamwerks/openclaw-hooks) | Runtime enforcement, cost alerts, FORGE phase tracking, sub-agent notifications | `npm install -g openclaw-hooks` |
| [openclaw-secrets-plugin](https://github.com/bamwerks/openclaw-secrets-plugin) | Tiered secrets (Open/Controlled/Restricted), TOTP 2FA approval, OS keychain integration | Follow plugin README |
| [openclaw-search](https://github.com/bamwerks/openclaw-search) | Self-hosted SearXNG — unlimited web search, no API keys, no rate limits | `docker compose up -d` |

See [ECOSYSTEM.md](./ECOSYSTEM.md) for a full architecture diagram and progression guide.

---

## Quick Start

### 1. Clone and adapt

```bash
git clone https://github.com/bamwerks/openclaw-starter.git my-openclaw-setup
cd my-openclaw-setup
# Remove the git history and start fresh
rm -rf .git && git init && git checkout -b main
```

### 2. Set up memory

```bash
mkdir -p ~/.openclaw/workspace/memory
cp memory/templates/MEMORY.md.template ~/.openclaw/workspace/memory/MEMORY.md
cp memory/templates/daily-log.md.template ~/.openclaw/workspace/memory/$(date +%Y-%m-%d).md
```

### 3. Install git hooks

```bash
# In each repo you want to enforce governance on:
bash git-hooks/install.sh /path/to/your/repo
```

### 4. Set up macOS service (optional)

See [`macos/setup.md`](./macos/setup.md) for a step-by-step guide to running OpenClaw as a LaunchDaemon that survives reboots.

### 5. Configure the daily pipeline

Review [`pipeline/cron-schedule.md`](./pipeline/cron-schedule.md) and adapt the cron schedule to your number of agents and time zone.

---

## Architecture Overview

```mermaid
graph TD
    T3[🎯 Executive Layer — Tier 3
Morning brief from all swarm channels
Auto-creates tasks · Resolves autonomously]
    T2[🔍 Swarm Layer — Tier 2
Swarm leads synthesize specialist output
Validate accuracy · Post to Discord]
    T1[⚙️ Specialist Layer — Tier 1
Agents run domain searches
Write structured memory: Observations · Concerns · Opportunities · Recommendations]

    T3 -->|reads swarm channel reports| T2
    T2 -->|reads agent memory files| T1

    style T3 fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style T2 fill:#1a3a2a,stroke:#4ade80,color:#fff
    style T1 fill:#2a2a1a,stroke:#facc15,color:#fff
```

Each layer produces structured output (Observations / Concerns / Opportunities / Recommendations) that the layer above can read and synthesize. See [`docs/architecture.md`](./docs/architecture.md) for details.

---

## Related Repos

- **[openclaw-hooks](https://github.com/bamwerks/openclaw-hooks)** — Curated hook library for OpenClaw events
- **[openclaw-secrets-plugin](https://github.com/bamwerks/openclaw-secrets-plugin)** — Secrets management plugin for agent swarms
- **[openclaw-search](https://github.com/bamwerks/openclaw-search)** — Local SearXNG search integration

---

## Contributing

This repo is a starter kit, not a polished product. If you find patterns that work better, open an issue or PR.

- Follow the [git hook conventions](./git-hooks/README.md) — PRs require issue references
- Keep content generic — no org-specific paths, secrets, or credentials
- Improvements to templates are especially welcome

---

## License

Copyright (c) 2026 Brandt Meyers.

Licensed under the [Apache License, Version 2.0](./LICENSE). See [NOTICE](./NOTICE).
