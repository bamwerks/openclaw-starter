# Cron Schedule — Daily Pipeline Timing

## Pipeline Wave Overview

```mermaid
graph LR
    T1[⚙️ Tier 1\nSpecialist Agents\nRun in parallel\n06:00–06:45]
    T2[🔀 Tier 2\nSwarm Leads\nSynthesize member logs\n07:00–07:15]
    T3[📋 Tier 3\nExecutive Brief\nCross-swarm synthesis\n07:30–07:45]
    D[💬 Discord\nMorning brief delivered]

    T1 -->|buffer| T2
    T2 -->|buffer| T3
    T3 --> D

    style T1 fill:#1a3a2a,stroke:#4ade80,color:#fff
    style T2 fill:#2a2a1a,stroke:#facc15,color:#fff
    style T3 fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style D fill:#1a2a3a,stroke:#60a5fa,color:#fff
```

## Recommended Schedule

The pipeline runs in three waves. Each wave must complete before the next starts. Build in buffer time — agents occasionally run long.

```
# ┌─ min   ┌─ hour   ┌─ dom   ┌─ mon   ┌─ dow
# │        │         │        │        │
# Tier 1 — Specialist agents (run in parallel)
0  6  *  *  *   openclaw task "Tier 1: {AGENT_NAME} daily reflection" ...

# Tier 2 — Swarm leads (run after Tier 1 buffer)
0  7  *  *  *   openclaw task "Tier 2: {SWARM_NAME} synthesis" ...

# Tier 3 — Executive brief (run after Tier 2 buffer)
30 7  *  *  *   openclaw task "Tier 3: Morning brief" ...
```

## Timing by Agent Count

| Agents | Tier 1 window | Tier 2 start | Tier 3 start | Brief ready |
|--------|--------------|--------------|--------------|-------------|
| 1–5    | 06:00–06:15  | 06:30        | 07:00        | 07:15       |
| 6–15   | 06:00–06:25  | 06:45        | 07:15        | 07:30       |
| 16–30  | 06:00–06:45  | 07:00        | 07:45        | 08:00       |
| 31–50  | 05:30–06:30  | 07:00        | 08:00        | 08:30       |

> **Rule of thumb:** Allow 2–3 minutes per Tier 1 agent. Add 50% buffer. Tier 2 and 3 are fast (5–10 min each) regardless of swarm size — they read files, not run searches.

## Stagger Large Swarms

If you have 20+ Tier 1 agents, stagger their start times to avoid hitting API rate limits:

```
# Stagger Tier 1 across 30 minutes for a 20-agent swarm
# Group A (agents 1-7):  06:00
# Group B (agents 8-14): 06:10
# Group C (agents 15-20): 06:20
0  6  *  *  *   openclaw task "Group A reflection" ...
10 6  *  *  *   openclaw task "Group B reflection" ...
20 6  *  *  *   openclaw task "Group C reflection" ...
```

## Recommended OpenClaw Cron Format

```bash
# Using openclaw cron (in openclaw.json or via CLI):
openclaw cron add "0 6 * * *" "Tier 1 daily reflection — {AGENT_NAME}" \
  --model sonnet \
  --timeout 300 \
  --prompt-file ~/.openclaw/workspace/pipeline/templates/tier1-agent-reflection.md
```

Or in `openclaw.json`:
```json
{
  "cron": [
    {
      "schedule": "0 6 * * *",
      "name": "Tier 1 — {AGENT_NAME} daily reflection",
      "model": "anthropic/claude-sonnet-4-5",
      "prompt": "file:~/.openclaw/workspace/pipeline/templates/tier1-agent-reflection.md",
      "timeout": 300
    }
  ]
}
```

## Weekend Behavior

Options:
1. **Run as usual** — recommended if your domain has 24/7 activity (security, infra monitoring)
2. **Reduced schedule** — Tier 1 only, skip Tier 2/3 synthesis
3. **Pause** — skip Tier 1, run Monday with a "weekend rollup" prompt

Use cron day-of-week field to control this:
```
# Weekdays only:
0 6 * * 1-5  openclaw task ...

# Weekends — lighter schedule:
0 8 * * 6,0  openclaw task "Weekend monitor" ...
```

## Time Zone Note

All cron times should be in your local time zone. OpenClaw uses the system time zone unless overridden. Set your system time zone before configuring cron:

```bash
# macOS:
sudo systemsetup -settimezone "America/Los_Angeles"

# Linux:
timedatectl set-timezone America/Los_Angeles
```
