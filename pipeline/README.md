# Daily Intelligence Pipeline

The pipeline is a three-tier daily reporting system where each tier feeds the next. It runs on cron, requires no human intervention, and produces a morning brief by the time you start your day.

## How It Works

```
06:00 — Tier 1: All specialist agents run their domain searches
          Each agent reads its memory, searches its domain,
          writes structured output to its memory file.

06:30 — Tier 2: Swarm leads synthesize their team's output
          Each swarm lead reads its specialists' memory files,
          validates for consistency, posts a channel digest to Discord.

07:00 — Tier 3: Executive brief
          One orchestrator reads all swarm channels,
          cross-validates findings, surfaces priorities,
          writes the final brief.
```

## Tier Responsibilities

### Tier 1 — Specialist Agents
- **Input:** Their own memory file + domain search results
- **Output:** Structured `YYYY-MM-DD.md` with OCOR schema (see `memory/schema.md`)
- **Model:** Sonnet-class (balanced cost/capability)
- **Prompt template:** `templates/tier1-agent-reflection.md`

### Tier 2 — Swarm Leads
- **Input:** All member files from their swarm
- **Output:** Synthesized swarm summary + Discord post
- **Model:** Sonnet-class
- **Prompt template:** `templates/tier2-swarm-synthesis.md`

### Tier 3 — Executive Brief
- **Input:** All swarm Discord channels
- **Output:** Prioritized morning brief, task creation for action items
- **Model:** Opus-class (high stakes, strategic synthesis)
- **Prompt template:** `templates/tier3-executive-brief.md`

## Timing Considerations

The pipeline assumes Tier 1 completes before Tier 2 starts. Build in a buffer (30 min recommended). See `cron-schedule.md` for timing recommendations by agent count.

## Failure Handling

- If a Tier 1 agent fails, its memory file is stale. Tier 2 should note this explicitly.
- If Tier 2 fails, Tier 3 should read Tier 1 files directly and note the synthesis gap.
- Always write *something* — a partial output with `[ERROR]` is better than silence.

## Output Location

All agents write to their own memory file:
```
~/.openclaw/workspace/memory/YYYY-MM-DD.md
```

Swarm leads post to Discord via webhook (see `../discord/webhook-pattern.md`).
