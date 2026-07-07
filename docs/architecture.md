# Architecture — How It All Fits Together

## Overview

OpenClaw Starter is organized around three principles:

1. **Agents are stateless; files are memory** — Every session starts fresh. Continuity comes from structured files, not agent memory.
2. **Tiers communicate through files and Discord** — Agents don't call each other directly. They write files and post to channels. The next tier reads.
3. **Governance is enforced at the edges** — Git hooks, structured schemas, and validation loops prevent drift before it compounds.

---

## System Diagram

```mermaid
graph TD
    GW[⚙️ OpenClaw Gateway
LaunchDaemon — always running
Port: OPENCLAW_PORT]

    GW --> MS[💬 Main Session
Interactive / orchestrator]
    GW --> CS[🕐 Cron Sessions
Tier 1: 12AM–4:30AM
Tier 2: 4:45AM–5:20AM
Tier 3: 5:30AM]

    MS --> MEM[📁 Memory Layer
~/.openclaw/workspace/memory/
MEMORY.md · YYYY-MM-DD.md
completed.md · swarm/]
    CS --> MEM

    MEM --> D[💬 Discord
#swarm-reports
#morning-brief
#agent-alerts]

    style GW fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style MS fill:#2a1a3a,stroke:#c084fc,color:#fff
    style CS fill:#1a3a2a,stroke:#4ade80,color:#fff
    style MEM fill:#2a2a1a,stroke:#facc15,color:#fff
    style D fill:#1a2a3a,stroke:#60a5fa,color:#fff
```

---

## Component Relationships

### OpenClaw Gateway
The always-running process that handles incoming messages, cron triggers, and agent sessions. Runs as a LaunchDaemon for system-level persistence.

**Inputs:** Messages (Discord, etc.), cron schedule, manual invocation  
**Outputs:** Agent sessions, responses

### Memory Layer
The file system is the shared state between all agents. Files are the only way agents communicate with future sessions of themselves or the tier above them.

**Read by:** Every agent that needs context  
**Written by:** Every agent that produces output  
**Schema:** OCOR format (see `memory/schema.md`)

### Daily Pipeline
Three-tier cron-driven pipeline. Each tier is a cron job that spawns an OpenClaw session.

**Tier 1** → writes memory files  
**Tier 2** → reads Tier 1 files, writes synthesis + Discord post  
**Tier 3** → reads Discord + Tier 2 files, writes brief + creates tasks

### Discord
Real-time communication layer. Agents post via webhook. Swarm leads and executive brief agent read via bot API.

**Posts:** Tier 2 (swarm synthesis), Tier 3 (executive brief), monitors (alerts)  
**Reads:** Tier 2 (previous day's context), Tier 3 (all swarm channels)

### Git Governance
Hooks enforce the workflow at commit time. No direct pushes to main. No commits without issue references. Every change is traceable.

---

## Data Flow — Daily Pipeline

```mermaid
sequenceDiagram
    participant Cron
    participant T1 as Tier 1 Agents
    participant MEM as Memory Files
    participant T2 as Tier 2 Swarm Leads
    participant Discord
    participant T3 as Tier 3 Executive
    participant Human

    Note over Cron,T1: 12:00 AM – 4:30 AM
    Cron->>T1: trigger (staggered, parallel)
    T1->>MEM: read MEMORY.md + yesterday log
    T1->>T1: run domain searches
    T1->>MEM: write YYYY-MM-DD.md (OCOR format)

    Note over Cron,T2: 4:45 AM – 5:20 AM
    Cron->>T2: trigger (per swarm)
    T2->>MEM: read all member files
    T2->>T2: cross-validate, flag conflicts
    T2->>Discord: post to #swarm-reports

    Note over Cron,T3: 5:30 AM
    Cron->>T3: trigger
    T3->>Discord: read all #swarm-reports
    T3->>T3: cross-validate across swarms
    T3->>T3: create GitHub issues for actions
    T3->>Discord: post to #morning-brief

    Note over Human: 6:00 AM
    Human->>Discord: reads #morning-brief ✅
```

---

## Key Design Decisions

### Why files instead of a database?
Files are readable, debuggable, diffable, and survive every kind of agent crash. A database requires a schema migration whenever the structure changes. Files are forgiving. When something breaks, you `cat` the file and see exactly what happened.

### Why Discord instead of a dedicated dashboard?
Discord is already where humans are. A dashboard requires maintenance, hosting, and a separate login. Discord gives you search, history, mobile notifications, and threading for free. The cost is that your memory is slightly more structured to fit into messages.

### Why three tiers instead of one big agent?
Token efficiency and parallelism. A single "summarize everything" agent would need all the context at once — expensive and slow. Three tiers keep each layer focused, and Tier 1 runs in parallel across all agents simultaneously.

### Why cron instead of event-driven?
Predictability. Cron jobs run at a known time, produce a known output, and fail in a known way. Event-driven pipelines have cascading failure modes that are hard to debug at 7am when you need your brief.
