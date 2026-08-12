# Fix → Evaluate → Loop Until Done

An agent skill for AI coding assistants (Grok, Cursor, etc.) that **does not stop after the first fix**.

This is a **skill** (markdown instructions + a tiny installer), not a platform or runtime.

Most agent failures look like this:

```
fix → restart → "should work now!" → user tests → still broken → roast → fix again
```

This method enforces:

```
define DONE → fix → evaluate (logs/tests/runtime) → not done? → fix → evaluate → … → DONE
```

Born from debugging a Telegram bot pipeline (yt-dlp → vision bridge → 27B synthesis) where every layer "worked" in isolation but the user still got *"I cannot watch YouTube"*.

## Install (one-liner from a clone)

```bash
git clone https://github.com/bentruongclub/fix-evaluate-loop.git
cd fix-evaluate-loop
chmod +x install.sh
./install.sh                # → ~/.grok/skills/fix-evaluate-loop
# ./install.sh --target cursor   # → ~/.cursor/skills/fix-evaluate-loop
# ./install.sh --target project  # → ./.cursor/skills/fix-evaluate-loop
# ./install.sh --target all
# ./install.sh --dry-run
```

Then invoke:

```
/fix-evaluate-loop Science Learner must analyze YouTube Shorts end-to-end without refusing
/until-done <task + success criteria>
```

### Manual copy (if you prefer)

```bash
mkdir -p ~/.grok/skills/fix-evaluate-loop/references
cp SKILL.md ~/.grok/skills/fix-evaluate-loop/
cp references/hermes-telegram.md ~/.grok/skills/fix-evaluate-loop/references/
```

### Any agent (paste)

Paste `SKILL.md` into your system prompt or read it at the start of a fix session. The agent must:

1. Write a **Done Checklist** before coding
2. **Fix** one failure mode at a time
3. **Evaluate** with independent evidence (not "I changed the file")
4. Loop until all checklist items pass or report `BLOCKED`

## Worked example

See [EXAMPLES.md](./EXAMPLES.md) for the Hermes / YouTube Shorts round log (honest, checklist-driven).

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
|------|--------|
| `SKILL.md` | Full agent instructions (frontmatter + workflow) |
| `install.sh` | Copy skill into local Grok/Cursor skill dirs |
| `EXAMPLES.md` | One worked example with done checklist |
| `references/hermes-telegram.md` | Evaluation checklist for Hermes Telegram bots |
| `publish-to-github.sh` | Maintainer helper to publish the repo |

## vs other patterns

| Pattern | Focus |
|---------|--------|
| **fix-evaluate-loop** | Runtime proof the user's goal is met |
| **check-work** | Post-hoc review of session diffs (limited rounds) |
| **implement → review → fix** | New features with reviewer personas |

Use **fix-evaluate-loop** when the system must *actually work*, not just compile.

## License

MIT — use, fork, roast your agents with it.
