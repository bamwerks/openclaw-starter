# OCOR Schema — Observations, Concerns, Opportunities, Recommendations

The OCOR schema is a structured format for agent output that enables synthesis, validation, and cross-agent comparison. Every Tier 1 agent writes OCOR. Every Tier 2 swarm lead synthesizes OCOR. The executive brief draws from OCOR across all swarms.

---

## Why Four Sections?

Each section has a distinct function:

| Section | Question it answers | Who acts on it |
|---|---|---|
| **Observations** | What is true right now? | Everyone reads these |
| **Concerns** | What needs attention? | Swarm lead prioritizes |
| **Opportunities** | What could be better? | Orchestrator routes |
| **Recommendations** | What should happen? | Human or orchestrator decides |

Keeping them separate prevents conflation. An "Observation" that's actually a hidden recommendation is bad signal. A "Concern" that has no supporting Observation is speculation.

---

## Section Definitions

### Observations
**What:** Factual findings from searches, monitoring, or analysis.  
**Rules:**
- State facts, not opinions
- Always include a source: `[SEARCH]`, `[FILE]`, `[TOOL]`, `[MEMORY]`
- If unverified, mark `[UNVERIFIED]` — don't omit, but don't present as fact
- Max 5 bullets per agent per day
- Each bullet: 1–2 sentences

**Good:**
> - [SEARCH: HackerNews 2025-01-15] Node.js 22.x introduces a breaking change in the `fs.watch` API that may affect file-watching agents on macOS.

**Bad:**
> - Things look fine today.

---

### Concerns
**What:** Items requiring attention — risks, anomalies, degradation, threats.  
**Rules:**
- Every Concern must reference at least one Observation
- Be specific: what, why it matters, potential impact
- Do NOT include resolved items (see `completed.md`)
- Max 3 per agent per day (if you have more, you're not prioritizing)
- Format: `CONCERN: [description] — [why it matters] — [suggested owner/action]`

**Good:**
> - CONCERN: Node.js breaking change in fs.watch (see Observation 1) — may cause file-watching agents to miss events silently — owner: platform team, action: test on Node 22 before upgrading

**Bad:**
> - CONCERN: Need to check on things

---

### Opportunities
**What:** Things that could be improved, automated, or leveraged.  
**Rules:**
- Distinct from Concerns — not urgent, but valuable
- Include effort estimate: `low` (hours), `med` (days), `high` (weeks+)
- Include potential value: what gets better if this is done?
- Max 3 per agent per day
- Format: `OPPORTUNITY: [description] — [value] — [effort: low/med/high]`

**Good:**
> - OPPORTUNITY: Automate log rotation config for new server deployments — eliminates manual step that caused this week's disk incident — effort: low

**Bad:**
> - OPPORTUNITY: Everything could be better

---

### Recommendations
**What:** Concrete, actionable next steps.  
**Rules:**
- Every Recommendation must reference a Concern or Opportunity
- Be specific enough that someone could act on it without context
- Include: what to do, why now (urgency), who should do it
- Max 3 per agent per day
- Format: `ACTION: [what] — [why now] — [who]`

**Good:**
> - ACTION: Test file-watching agents on Node 22 in a staging environment before the next Node upgrade — upgrade window is next Thursday — platform team

**Bad:**
> - ACTION: Look into the Node thing

---

## Length Limits

| Section | Max items | Max length per item |
|---|---|---|
| Observations | 5 | 2 sentences |
| Concerns | 3 | 3 sentences |
| Opportunities | 3 | 3 sentences |
| Recommendations | 3 | 3 sentences |
| **Total file** | — | **~500 words** |

These limits are not suggestions. Longer files are harder to synthesize, more expensive to process, and usually indicate the agent is not prioritizing.

---

## The `completed.md` Anti-Stale Pattern

Without a completion mechanism, agents re-flag resolved concerns indefinitely. This is noise.

When a Concern is resolved:
1. Move it to `~/.openclaw/workspace/memory/completed.md`
2. Record: original date flagged, resolution, who closed it, lesson learned
3. Agents must read `completed.md` and skip any item listed there

```markdown
## Completed Items

### [YYYY-MM-DD] {concern title}
- **Flagged:** YYYY-MM-DD
- **Resolution:** what was done
- **Closed by:** who/what closed it
- **Lesson:** what to remember for next time
```

Swarm leads should verify that members are using `completed.md` and flag members who keep surfacing already-resolved items.

---

## Validation Rules

Before writing output, an agent should self-check:

- [ ] Every Concern has at least one supporting Observation
- [ ] Every Recommendation references a Concern or Opportunity
- [ ] No Observation is a hidden opinion
- [ ] No Recommendation is vague ("look into", "check on", "consider")
- [ ] Completed items are not re-flagged
- [ ] Total length is under 500 words
- [ ] All sources are cited
