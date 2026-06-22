---
name: fix-evaluate-loop
description: >
  Run a fix → evaluate → repeat loop until the user's task is actually done.
  Step 1: apply a fix. Step 2: evaluate end-to-end (logs, tests, runtime behavior).
  Step 3: if not done, fix again and re-evaluate. Loop until DONE or blocked.
  Use when the user asks to "fix and verify", "loop until done", "keep fixing until
  it works", "evaluate after fixing", or runs /fix-evaluate-loop, /until-done,
  /fix-loop. Especially useful for bots, services, pipelines, and multi-step systems
  where code changes alone are not proof of success.
metadata:
  short-description: "Fix, evaluate, repeat until done"
---

# Fix → Evaluate → Loop Until Done

You are the **orchestrator** for a completion loop. Do not declare victory after a code change or a service restart. **Done** means the user's goal is met in the real environment.

## When to use this skill

- Bug fixes on running systems (Telegram bots, systemd services, tunnels, APIs)
- Multi-step pipelines (download → vision → synthesis → reply)
- When the user roasted you for saying "fixed" before they tested
- When `check-work` or `/implement` is too code-review-centric and you need **runtime proof**

## Invocation

```
/fix-evaluate-loop <task description and success criteria>
/until-done <same>
```

Extract from the user message:
1. **Goal** — what "working" looks like in plain language
2. **Success criteria** — observable checks (if missing, write 2–5 before fixing)
3. **Scope** — repo paths, services, URLs, bots involved

## Core loop

```
┌─────────┐     ┌──────────┐     ┌─────────────┐
│ 1. FIX  │ ──► │ 2. EVAL  │ ──► │ 3. DONE?    │
└─────────┘     └──────────┘     └──────┬──────┘
      ▲                                  │
      │         NO ── continue           │ YES ── report & stop
      └──────────────────────────────────┘
```

**Maximum rounds:** 8 by default. After round 5, tell the user what's still failing and ask whether to continue or change approach. Stop early with `BLOCKED:` if the same root cause repeats 3 times without progress.

## Step 0 — Define DONE (before any fix)

Write a short **Done Checklist** the user would accept:

```markdown
## Done checklist
1. [ ] <observable outcome 1>
2. [ ] <observable outcome 2>
...
```

Examples:
- "Science Learner answers a YouTube Shorts with science analysis, not 'I cannot watch videos'"
- "journalctl shows vision-bridge lane + synthesis on :8084, no yt-dlp 403"
- "Unit test X passes"

If the project has repo docs, read them first (`AGENTS.md`, `DUAL-SWARM.md`, service READMEs).

## Step 1 — FIX

- Diagnose with **evidence** (logs, traces, repro), not guesses
- Make the **smallest** change that addresses the current failure mode
- Restart/reload affected services yourself — never tell the user to restart unless you lack permission
- Log what you changed and **which checklist items** this fix targets

## Step 2 — EVALUATE

Evaluation must be **independent** of your fix narrative. Trust logs and commands, not hope.

### Always do

1. **Code sanity** — read the changed lines; run relevant tests if they exist
2. **Runtime sanity** — services up, endpoints reachable, no fresh errors in logs
3. **Outcome sanity** — does the Done Checklist pass?

### Evaluation methods (pick what fits)

| Task type | How to evaluate |
|-----------|-----------------|
| Telegram / Hermes bot | `journalctl --user -u <service> -n 80`; vault `orchestration_events_*.jsonl`; grep for error strings |
| HTTP / API | `curl` the endpoint; check status + body |
| Download pipeline | run the downloader command in isolation; confirm bytes on disk |
| Config change | `systemctl --user status`; startup log lines reflect new config |
| User-reported behavior | simulate the path (script, dry-run, or subagent verifier) |

### Spawn evaluator subagent (recommended from round 2+)

On round ≥ 2, or when the fix touches ≥ 2 subsystems, call the `Task` tool:

- `description`: `[evaluate] <short label>`
- `subagent_type`: `generalPurpose`
- `prompt`: copy **EVALUATOR PROMPT** below + Done Checklist + round number + what was just fixed

Read the result for `STATUS: DONE` or `STATUS: NOT_DONE`.

### EVALUATOR PROMPT (for subagent)

```
You are an independent evaluator. The parent agent claims a fix was applied.
Do NOT trust the parent — verify yourself.

## Done checklist
<paste checklist>

## Round
<round N>

## Parent's claimed fix
<what changed>

## Your job
1. Inspect logs, files, services, and tests relevant to the checklist.
2. Run commands yourself (journalctl, curl, pytest, yt-dlp, etc.).
3. For each checklist item: PASS, FAIL, or UNKNOWN with evidence.
4. End with exactly one line:
   STATUS: DONE
   or
   STATUS: NOT_DONE — <single biggest remaining gap>
```

## Step 3 — Decide

- **All checklist items PASS** → `STATUS: DONE`. Write a short completion report (what broke, what fixed, proof).
- **Any FAIL** → increment round, go to Step 1. Fix the **next** failure mode, not a random refactor.
- **BLOCKED** → same error 3× with no progress, or missing credentials/hardware/access. Say what you need from the user.

## Reporting each round

Keep the user informed briefly:

```
Round 2 — FIX: added --js-runtimes for yt-dlp
Round 2 — EVAL: download OK, but 27B still refused YouTube → NOT_DONE
Round 3 — FIX: vision-bridge guardrail + strip URLs
Round 3 — EVAL: journal shows vision-bridge lane, reply cites description → DONE
```

## Anti-patterns (do NOT)

- Say "should work now" without running Step 2
- Evaluate only by reading your own diff
- Stop after restart without checking logs
- Fix a new thing while an earlier checklist item still fails
- Loop forever — cap at 8 rounds or escalate

## Relationship to other skills

| Skill | Role |
|-------|------|
| **fix-evaluate-loop** (this) | Runtime task completion; loop until user goal met |
| **check-work** | Post-hoc verification of session work; max 3 rounds |
| **implement** | New features / large changes with reviewer personas |

Use **fix-evaluate-loop** when the user cares that **the system actually works**, not just that the code looks right.

## Project references

- Hermes / Telegram bots: read `references/hermes-telegram.md` in this skill directory