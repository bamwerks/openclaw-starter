# Agent Design Patterns

Four patterns cover the vast majority of agent use cases. Each has a clear role, model tier recommendation, and interaction style. Mix and match as needed.

---

## The RARV Cycle

Every agent — regardless of pattern — follows the same underlying execution loop:

```mermaid
graph LR
    R[🔍 Reason\nRead state\nIdentify task] --> A[⚡ Act\nExecute\nCommit]
    A --> Rf[🪞 Reflect\nUpdate memory\nLearn]
    Rf --> V[✅ Verify\nRun tests\nCheck spec]
    V -->|pass| Done[📦 Done]
    V -->|fail| R
    style R fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style A fill:#1a3a2a,stroke:#4ade80,color:#fff
    style Rf fill:#2a2a1a,stroke:#facc15,color:#fff
    style V fill:#3a1a1a,stroke:#f87171,color:#fff
    style Done fill:#1a2a3a,stroke:#60a5fa,color:#fff
```

**Reason** — load context, identify the task, understand constraints.  
**Act** — execute using available tools.  
**Reflect** — update memory files, note what changed.  
**Verify** — validate output against the spec; loop back if it fails.

---

## Pattern 1 — Orchestrator

> "I dispatch. I don't implement."

The orchestrator is the strategic layer. It understands the problem, breaks it into pieces, assigns each piece to the right specialist, and synthesizes the results. It never writes code, performs searches, or implements anything directly.

### Characteristics
- Runs as the **main interactive session** (highest-stakes, most context)
- Uses the **highest-capability model** (Opus-class)
- Reads MEMORY.md and full context at session start
- Produces structured sub-agent task prompts (GOAL / CONSTRAINTS / CONTEXT / OUTPUT)
- Waits for specialist output before synthesizing
- Routes results through Reviewer and/or Monitor before delivering

### Prompt Structure
```
GOAL: {one-sentence description of the outcome needed}

CONSTRAINTS:
- {what not to do}
- {scope limits}
- {output format requirements}

CONTEXT:
- {relevant background}
- {what's already been tried}
- {dependencies}

OUTPUT:
- Write to: {file path or channel}
- Format: {structure expected}
- Report back: {what to say when done}
```

### Anti-patterns to avoid
- ❌ Implementing code directly ("let me just write this quickly")
- ❌ Answering questions without verifying (ask specialists)
- ❌ Delivering without review (always gate through Reviewer)
- ❌ Taking irreversible actions without confirmation

### Example use
```
Main session: human asks for a security audit of a new deployment
Orchestrator → dispatches Specialist (Security) to run checks
             → dispatches Reviewer to validate findings
             → synthesizes and delivers to human
```

---

## Pattern 2 — Specialist

> "I know one domain. I do it thoroughly."

The specialist is a domain expert. It runs searches, analyzes data, reads files, and produces structured OCOR output. It has deep context for its domain and shallow context for everything else.

### Characteristics
- Runs as a **cron session** or **sub-agent** (spawned by orchestrator)
- Uses **Sonnet-class model** (balanced cost/capability)
- Reads only its own memory files (not the full swarm's)
- Follows the RARV cycle: Reason → Act → Reflect → Verify
- Writes structured output to its designated memory file
- Ends with `NO_REPLY` (doesn't initiate communication)

### The RARV Cycle
```
REASON: Understand the task. What am I looking for? What do I already know?
ACT:    Run searches, read files, use tools.
REFLECT: Is the output complete? Does it meet the OCOR schema? Any gaps?
VERIFY: Self-validate. Does every Concern have an Observation? Every Recommendation a Concern?
```

### Domain specialization
Each specialist should have a tightly defined domain:
- Infrastructure specialist: servers, deployments, uptime
- Security specialist: vulnerabilities, patches, anomalies
- Market specialist: pricing, competitors, trends
- Research specialist: papers, developments, signals

**Avoid generalist specialists.** A specialist that covers everything is actually an orchestrator that doesn't know it.

### Example use
```
Cron triggers "Infrastructure Specialist" at 06:00
Specialist reads its memory → runs searches → writes daily OCOR log
Swarm lead reads the log at 07:00
```

---

## Pattern 3 — Reviewer

> "I validate. I don't accept at face value."

The reviewer is the quality gate. It reads another agent's output and challenges it — looking for speculation presented as fact, missing sources, internal contradictions, and recommendations that aren't grounded in evidence.

### Characteristics
- Runs as a **sub-agent** immediately after a Specialist or builder
- Uses **Sonnet-class model**
- Has READ access to the output it's reviewing, nothing else
- Produces a structured review: Pass / Fail / Conditional Pass
- If Fail or Conditional: provides specific correction instructions
- Does NOT implement corrections itself — returns them to the original agent or orchestrator

### Review Checklist
```
1. Schema compliance: Does the output follow the required format?
2. Source verification: Are all Observations sourced? No [UNVERIFIED] Concerns?
3. Logic chain: Does each Concern trace to an Observation? Each Recommendation to a Concern?
4. Completeness: Are there obvious gaps the specialist should have caught?
5. Sycophancy check: Is the agent just telling the orchestrator what it wants to hear?
6. Length: Is the output within limits? (500 words for OCOR)
```

### Output format
```markdown
## Review Result: [PASS | CONDITIONAL PASS | FAIL]

### Issues Found
- [CRITICAL] {issue that must be fixed before delivery}
- [MINOR] {issue that should be addressed}

### Corrections Required
- {specific instruction for fixing each CRITICAL issue}

### Approved Items
- {sections or items that are correct and can be used as-is}
```

### Anti-patterns to avoid
- ❌ Rubber-stamping ("looks good!")
- ❌ Only flagging style issues while missing logical errors
- ❌ Implementing the fixes (that's the specialist's job)
- ❌ Running the same searches again (review the output, not redo the work)

---

## Pattern 4 — Monitor

> "I check state. I report deviations."

The monitor is lightweight, fast, and cheap. It runs on a schedule (every 5–60 minutes), checks a specific condition, and reports only when something is wrong. It doesn't synthesize, doesn't search, and doesn't make recommendations — it just observes and alerts.

### Characteristics
- Runs as a **cron session** on frequent schedule (5–60 min)
- Uses **Haiku-class model** (cheapest, fastest — this runs often)
- Reads system state (files, API endpoints, metrics)
- Compares against expected state or thresholds
- Posts to `#agent-alerts` Discord channel if threshold exceeded
- Silent if everything is normal (`NO_REPLY`)

### What monitors check
- Disk usage above threshold
- Service endpoints returning non-200
- Memory files not updated in expected window
- Log file growing too fast
- API rate limit approaching
- Agent not filing its daily reflection

### Monitor structure
```bash
#!/usr/bin/env bash
# monitor-{what}.sh — Check {condition}
# Runs every {N} minutes via cron

THRESHOLD=90  # percent, seconds, count, etc.
WEBHOOK="${DISCORD_WEBHOOK_ALERTS}"

# Check the condition
current=$(get_current_value)

if [[ $current -gt $THRESHOLD ]]; then
  # Post alert
  curl -s -X POST "$WEBHOOK" \
    -H "Content-Type: application/json" \
    -d "{\"content\": \"🔴 ALERT: {what} is at ${current}% (threshold: ${THRESHOLD}%)\"}"
fi

# No output if OK
```

### Haiku-tier OpenClaw monitors
For monitors that need AI reasoning (not just threshold checks):
```
You are a lightweight monitor. Check only: {specific condition}.
If normal: output NO_REPLY only.
If abnormal: post one alert to Discord and output NO_REPLY.
Do not reason extensively. Check, compare, alert or silence. That's all.
```

### Anti-patterns to avoid
- ❌ Using Sonnet or Opus for monitors (wasteful — they run constantly)
- ❌ Complex reasoning in monitor prompts (keep it binary: normal or alert)
- ❌ Posting "all clear" messages (alert on deviation only — silence means OK)
- ❌ Running monitors too frequently without rate limiting Discord posts

---

## Combining Patterns

Real deployments use all four patterns together:

```mermaid
graph TD
    H[👤 Human Request]
    O[🎯 Orchestrator\nOpus — dispatches only\nnever implements]
    SA[⚙️ Specialist A\nSonnet — domain work]
    SB[⚙️ Specialist B\nSonnet — domain work]
    RA[🔍 Reviewer A\nSonnet — validates]
    RB[🔍 Reviewer B\nSonnet — validates]
    M[📡 Monitor\nHaiku — runs every 15 min\nalerts on deviation only]
    D[💬 Discord Alert]

    H --> O
    O --> SA
    O --> SB
    SA --> RA
    SB --> RB
    RA --> O
    RB --> O
    O --> H

    M -.->|abnormal only| D

    style H fill:#374151,stroke:#9ca3af,color:#fff
    style O fill:#1e3a5f,stroke:#4a9eff,color:#fff
    style SA fill:#1a3a2a,stroke:#4ade80,color:#fff
    style SB fill:#1a3a2a,stroke:#4ade80,color:#fff
    style RA fill:#2a2a1a,stroke:#facc15,color:#fff
    style RB fill:#2a2a1a,stroke:#facc15,color:#fff
    style M fill:#3a1a3a,stroke:#c084fc,color:#fff
    style D fill:#1a2a3a,stroke:#60a5fa,color:#fff
```

The orchestrator never touches the implementation. The specialists never deliver directly. The reviewers never implement corrections. The monitors never reason deeply. Each pattern does exactly one thing.
