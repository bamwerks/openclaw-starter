# Memory Architecture

OpenClaw agents are stateless by default — each session starts fresh. Memory files are how agents maintain continuity across sessions, days, and agent handoffs.

## The Problem

Without memory, every agent session starts from zero. The agent has no context about:
- What it found yesterday
- What concerns are still open
- What it tried that didn't work
- What decisions have already been made

The solution is simple: agents read and write structured files. The files are the memory.

## File Structure

```
~/.openclaw/workspace/memory/
├── MEMORY.md               # Long-term curated memory (main session agent only)
├── AVOID.md                # Things to never do again (populated from failures)
├── INDEX.md                # Index of active concerns and decisions
├── YYYY-MM-DD.md           # Daily log (one per day, per agent)
├── completed.md            # Resolved items (prevents stale concerns)
│
└── {swarm-name}/
    ├── YYYY-MM-DD.md       # Per-agent daily files (named by agent)
    └── YYYY-MM-DD-synthesis.md  # Swarm lead synthesis
```

## Memory Tiers

### Tier 1 — Daily Logs (`YYYY-MM-DD.md`)
- Written every session
- Contains OCOR schema output (see `schema.md`)
- Kept for 30 days, then archived or summarized
- Fast to write, cheap to read

### Tier 2 — Long-Term Memory (`MEMORY.md`)
- Manually curated (or curated by the main orchestrator agent)
- Contains decisions, patterns, and persistent context
- Should NOT grow unbounded — summarize and trim regularly
- Read at the start of every main session

### Tier 3 — Avoidance Log (`AVOID.md`)
- Populated when something goes wrong
- Format: `[DATE] What happened — Why — What to never do again`
- Always loaded at session start
- Never delete entries, only add

## The `completed.md` Pattern

A common failure mode: an agent keeps flagging the same Concern day after day because it never knows the issue was resolved.

The fix: when a Concern is resolved, move it to `completed.md`:

```markdown
## Completed Items

### [2025-01-15] High disk usage on web server
- **Originally flagged:** 2025-01-10
- **Resolution:** Cleared old log files, added logrotate config
- **Closed by:** Infrastructure team
- **Lesson:** Log rotation was not configured on new servers
```

Agents should read `completed.md` and NOT re-flag items listed there.

## Memory Flow

```mermaid
graph TD
    T1[⚙️ Specialist Agent\nTier 1] -->|writes| DL[📄 Daily Log\nYYYY-MM-DD.md]
    DL -->|read by| SL[🔀 Swarm Lead\nTier 2]
    SL -->|writes| SS[📄 Swarm Synthesis\nYYYY-MM-DD-synthesis.md]
    SS -->|read by| EB[📋 Executive Brief\nTier 3]
    EB -->|writes| BF[📄 Brief File\nbriefs/YYYY-MM-DD.md]
    EB -->|posts to| D[💬 Discord]

    MEM[🧠 MEMORY.md\nLong-term curated] -->|read by| Main[🎯 Main Session\nOrchestrator]
    Main -->|curates| MEM

    style T1 fill:#1a3a2a,stroke:#4ade80,color:#fff
    style SL fill:#2a2a1a,stroke:#facc15,color:#fff
    style EB fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style Main fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style MEM fill:#2a2a1a,stroke:#facc15,color:#fff
    style DL fill:#374151,stroke:#9ca3af,color:#fff
    style SS fill:#374151,stroke:#9ca3af,color:#fff
    style BF fill:#374151,stroke:#9ca3af,color:#fff
    style D fill:#1a2a3a,stroke:#60a5fa,color:#fff
```

## Context Boundaries

Different agents should read different memory files:

| Agent Type | Reads | Writes |
|---|---|---|
| Main orchestrator | MEMORY.md, INDEX.md, today + yesterday | MEMORY.md, daily log |
| Specialist | Own daily log (yesterday) | Own daily log (today) |
| Swarm lead | All member logs, synthesis | Synthesis file |
| Executive brief | All swarm syntheses | Brief file |

**Do not give every agent access to all memory.** Context is expensive. Give agents the minimum they need.

## Retention Policy

Recommended:
- Daily logs: keep 30 days rolling
- Syntheses: keep 90 days
- Long-term memory: no limit, but trim aggressively
- Completed items: permanent record

You can automate log pruning with a nightly script:
```bash
find ~/.openclaw/workspace/memory -name "*.md" -mtime +30 \
  -not -name "MEMORY.md" -not -name "AVOID.md" \
  -not -name "completed.md" -not -name "INDEX.md" \
  | xargs rm
```
