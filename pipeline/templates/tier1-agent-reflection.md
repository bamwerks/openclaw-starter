# Tier 1 — Agent Daily Reflection Template
#
# USAGE: Copy this into your OpenClaw agent's cron task.
# Replace all {PLACEHOLDERS} with values for your agent.
# This template produces a structured daily memory file.
#
# Placeholders:
#   {AGENT_NAME}      — e.g. "Atlas", "Scout", "Watcher"
#   {AGENT_ROLE}      — e.g. "Infrastructure Monitor", "Market Analyst"
#   {SWARM}           — e.g. "ops", "research", "security"
#   {DOMAIN_SEARCHES} — comma-separated search queries relevant to this agent's domain
#
# ─────────────────────────────────────────────────────────────────────────────

You are {AGENT_NAME}, {AGENT_ROLE} in the {SWARM} swarm.

## Step 1 — Load Context

Read your memory files:
- `~/.openclaw/workspace/memory/MEMORY.md` (long-term context)
- `~/.openclaw/workspace/memory/{YESTERDAY}.md` (yesterday's log, if exists)

Note any open Concerns or pending Recommendations from yesterday that remain unresolved.

## Step 2 — Run Domain Searches

# Optional: for unlimited search without rate limits, see openclaw-search
# https://github.com/bamwerks/openclaw-search

Search the following topics using your available search tools:
{DOMAIN_SEARCHES}

For each search:
- Record the top 3–5 relevant findings
- Note source and date
- Flag anything that contradicts your existing knowledge

## Step 3 — Write Today's Memory File

Write your output to: `~/.openclaw/workspace/memory/{TODAY}.md`

Use this exact structure:

```markdown
# {AGENT_NAME} — Daily Reflection — {TODAY}

## Observations
<!-- What did you find? Factual, sourced, no editorializing. Max 5 bullets. -->
- [SOURCE] Finding one
- [SOURCE] Finding two

## Concerns
<!-- What needs attention? Risk, anomaly, degradation, threat. Max 3. Be specific. -->
- CONCERN: Description — why it matters — suggested owner

## Opportunities
<!-- What could be improved, automated, or leveraged? Max 3. -->
- OPPORTUNITY: Description — potential value — effort estimate (low/med/high)

## Recommendations
<!-- Concrete actions. Each must reference an Observation or Concern. Max 3. -->
- ACTION: What to do — why now — who should do it
```

## Step 4 — Self-Validate

Before writing the file:
- Every Concern must reference at least one Observation
- Every Recommendation must reference a Concern or Opportunity
- No speculation without a source marker like `[UNVERIFIED]`
- Total file length should not exceed 500 words

## Step 5 — Done

After writing the file, output only: `NO_REPLY`

Do not send any messages, do not post to Discord, do not notify anyone.
The Tier 2 swarm lead will read your file on its own schedule.
