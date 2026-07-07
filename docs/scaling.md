# Scaling — From 1 Agent to 40+ Agents

This guide covers the practical changes needed as your deployment grows. Each tier introduces new challenges and requires deliberate decisions.

```mermaid
graph LR
    S1[🌱 Stage 1\nSolo\n1–3 agents]
    S2[🌿 Stage 2\nSmall Swarm\n4–10 agents]
    S3[🌳 Stage 3\nMedium\n11–25 agents]
    S4[🏢 Stage 4\nLarge\n26–50 agents]

    S1 -->|add swarms + pipeline| S2
    S2 -->|full 3-tier + reviewers| S3
    S3 -->|infra agents + governance| S4

    style S1 fill:#1a3a2a,stroke:#4ade80,color:#fff
    style S2 fill:#2a2a1a,stroke:#facc15,color:#fff
    style S3 fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style S4 fill:#3a1a3a,stroke:#c084fc,color:#fff
```

---

## Stage 1 — Solo (1–3 agents)

**Structure:** No swarms, no pipeline. One or two specialists, one orchestrator.

**Setup:**
```
~/.openclaw/workspace/
├── MEMORY.md
├── memory/
│   └── YYYY-MM-DD.md
└── openclaw.json
```

**Model allocation:**
- Main session: Sonnet (Opus is overkill at this scale)
- Cron jobs: Haiku

**What you don't need yet:**
- Discord (use local files and terminal)
- Swarm structure
- Tier 2/3 pipeline
- Git hooks (unless you're disciplined early — recommended)

**First pain point:** Manual context loading. You'll start forgetting what each agent found last week.

**Fix:** Implement MEMORY.md discipline now. It costs nothing and saves you later.

---

## Stage 2 — Small Swarm (4–10 agents)

**Structure:** 1–2 swarms, simple daily pipeline.

**New requirements:**
- Per-swarm Discord channels
- Tier 1 + Tier 2 pipeline (Tier 3 optional)
- Swarm lead agent per swarm
- Dedicated memory directories per swarm

**Swarm memory structure:**
```
~/.openclaw/workspace/memory/
├── MEMORY.md
├── completed.md
├── INDEX.md
├── {swarm-a}/
│   ├── agent-1/YYYY-MM-DD.md
│   ├── agent-2/YYYY-MM-DD.md
│   └── YYYY-MM-DD-synthesis.md
└── {swarm-b}/
    └── ...
```

**Cost management:**
- Profile your actual token usage after 1 week
- Move frequent monitors to Haiku
- Keep Opus only for the main session (if at all — Sonnet may be sufficient)

**Common mistake:** Too much context per agent. Each specialist reads only its own memory, not the entire swarm's.

---

## Stage 3 — Medium Deployment (11–25 agents)

**Structure:** 3–5 swarms, full three-tier pipeline.

**New requirements:**
- Full Tier 1/2/3 pipeline with Tier 3 executive brief
- Staggered Tier 1 cron timing (10-minute offsets between groups)
- `completed.md` discipline enforced (stale concerns become a real problem)
- Log rotation (30-day rolling delete of daily files)
- Pipeline failure alerting

**API rate limiting becomes real:**
At 15+ parallel agents hitting the same model endpoint, you'll hit rate limits. Mitigations:
1. Stagger cron start times (see `pipeline/cron-schedule.md`)
2. Use multiple API keys if your provider allows
3. Route lower-priority agents through a cheaper/faster model

**Discord volume:**
15+ agents posting daily = 15+ messages in `#agent-reports`. Consider:
- Per-swarm channels (reduces noise per channel)
- Thread-based posting (each day = one thread)
- Summary-only posts (agent posts one line; full detail in file)

**Reviewer agents:**
At this scale, add dedicated Reviewer agents to the pipeline:
```
Tier 1 → Reviewer validates each specialist's output → Tier 2 synthesizes
```
This catches errors before they propagate.

---

## Stage 4 — Large Deployment (26–50 agents)

**Structure:** 5+ swarms, dedicated infrastructure agents, governance team.

**New requirements:**
- Orchestrator agent (monitors pipeline health, not domain)
- Pipeline health monitoring (are all Tier 1 agents filing on time?)
- Token budget tracking per swarm
- Memory pruning automation
- Incident response runbooks for common failures

**Infrastructure agents:**
At this scale, you need agents watching the agents:

| Agent | Role | Schedule |
|---|---|---|
| Pipeline Monitor | Checks all Tier 1 files were written on time | Runs at 06:45 |
| Token Tracker | Logs daily API spend per agent | Runs at 08:00 |
| Memory Pruner | Deletes logs older than 30 days | Runs weekly |
| Health Checker | Validates gateway is up, API keys are valid | Runs every 15 min |

**Cost at scale:**
A 40-agent deployment running daily Tier 1 reflections at ~1,000 tokens each = ~40,000 tokens/day for Tier 1 alone. Add Tier 2/3 synthesis and your main session, and you're looking at 60,000–100,000 tokens/day.

Use Haiku aggressively for:
- Monitors (high frequency, low complexity)
- Format validation (checking schema compliance)
- Simple summarization (not synthesis)

Reserve Sonnet for:
- Domain research (needs good judgment)
- Swarm synthesis (cross-validation)
- Code generation

Reserve Opus for:
- Executive brief (strategic synthesis)
- Complex orchestration
- Sensitive or high-stakes decisions

---

## Scaling Anti-Patterns

### The Omniscient Agent
One agent with access to every memory file, every swarm, every tool. Sounds powerful; is actually expensive, slow, and produces worse output than a focused specialist.
**Fix:** Scope each agent to its domain. More agents, less context per agent.

### The Daily Dumper
Memory.md grows without bounds because agents append everything instead of curating. After 3 months, the file is 50,000 words and no one reads it.
**Fix:** MEMORY.md gets a trim every 30 days. Only durable insights survive.

### The Silent Failure
A Tier 1 agent crashes and writes nothing. Tier 2 synthesizes 4 of 5 agents as if 5/5 filed. The missing agent's domain is invisible.
**Fix:** Swarm leads explicitly note absent agents. Pipeline Monitor alerts on any missing file 30 minutes after expected completion.

### The Stale Concern Loop
An agent flags the same Concern every day because no one used `completed.md`.
**Fix:** Mandate `completed.md` use from day one. Build it into the Tier 1 template self-validation checklist.

### The Model Upgrade Trap
All agents upgraded to the latest model because "better is better." Monthly cost 3x.
**Fix:** Benchmark before upgrading. The previous model may be sufficient for 80% of tasks.

---

## Migration Notes

### Moving from LaunchAgent to LaunchDaemon

If you started with a user-level LaunchAgent and want to migrate to a system LaunchDaemon:

1. Stop the LaunchAgent: `launchctl unload ~/Library/LaunchAgents/ai.openclaw.gateway.plist`
2. Create the dedicated user (see `macos/setup.md`)
3. Move files: `sudo mv ~/.openclaw /opt/openclaw/.openclaw && sudo chown -R openclaw /opt/openclaw`
4. Update `openclaw.json` with new paths
5. Install and start the LaunchDaemon

### Moving memory files to a new path

If you change the memory path, update:
1. All agent prompt templates (references to memory file paths)
2. Cron job prompts
3. Any hardcoded paths in scripts

Search for path references:
```bash
grep -r "\.openclaw/workspace/memory" ~/.openclaw/workspace/
```
