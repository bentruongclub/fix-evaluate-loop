# Fix → Evaluate → Loop Until Done

An agent skill for AI coding assistants (Grok, Cursor, etc.) that **does not stop after the first fix**.

Most agent failures look like this:

```
fix → restart → "should work now!" → user tests → still broken → roast → fix again
```

This method enforces:

```
define DONE → fix → evaluate (logs/tests/runtime) → not done? → fix → evaluate → … → DONE
```

Born from debugging a Telegram bot pipeline (yt-dlp → vision bridge → 27B synthesis) where every layer "worked" in isolation but the user still got *"I cannot watch YouTube"*.

## Quick start

### Grok / Cursor

Copy the skill into your skills folder:

```bash
# User-wide (all projects)
mkdir -p ~/.grok/skills/fix-evaluate-loop/references
cp SKILL.md ~/.grok/skills/fix-evaluate-loop/
cp references/hermes-telegram.md ~/.grok/skills/fix-evaluate-loop/references/

# Or project-scoped
mkdir -p .grok/skills/fix-evaluate-loop/references
cp SKILL.md .grok/skills/fix-evaluate-loop/
cp references/hermes-telegram.md .grok/skills/fix-evaluate-loop/references/
```

Invoke:

```
/fix-evaluate-loop Science Learner must analyze YouTube Shorts end-to-end without refusing
/until-done <task + success criteria>
```

### Any agent (manual)

Paste `SKILL.md` into your system prompt or read it at the start of a fix session. The agent must:

1. Write a **Done Checklist** before coding
2. **Fix** one failure mode at a time
3. **Evaluate** with independent evidence (not "I changed the file")
4. Loop until all checklist items pass or report `BLOCKED`

## The loop

| Step | Action |
|------|--------|
| **0** | Define observable success criteria |
| **1** | Fix the current failure |
| **2** | Evaluate: tests, logs, curl, vault traces, simulated user flow |
| **3** | All pass → **DONE**. Any fail → back to step 1 |

Cap: 8 rounds. Escalate after 5. `BLOCKED` if the same root cause repeats 3×.

## Files

| File | Purpose |
|------|---------|
| `SKILL.md` | Full agent instructions (frontmatter + workflow) |
| `references/hermes-telegram.md` | Example evaluation checklist for Hermes Telegram bots |

## vs other patterns

| Pattern | Focus |
|---------|--------|
| **fix-evaluate-loop** | Runtime proof the user's goal is met |
| **check-work** | Post-hoc review of session diffs (limited rounds) |
| **implement → review → fix** | New features with reviewer personas |

Use **fix-evaluate-loop** when the system must *actually work*, not just compile.

## Example round log

```
Round 1 — FIX: wire Qwen vision bridge like Gemma
Round 1 — EVAL: synthesis runs, but 27B says "I cannot watch" → NOT_DONE

Round 2 — FIX: strip YouTube URLs + vision-bridge guardrail
Round 2 — EVAL: journal shows vision-bridge lane, analysis in reply → DONE
```

## License

MIT — use, fork, roast your agents with it.