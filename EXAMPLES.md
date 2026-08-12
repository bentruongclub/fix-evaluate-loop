# Examples

One honest worked example from the Hermes / Science Learner Telegram path that inspired this skill. Details are drawn from `references/hermes-telegram.md` and the README. Log lines below are **illustrative reconstructions** of the patterns in that reference, not pasted production exports.

## YouTube Shorts → Science Learner (vision bridge)

### Context

Science Learner is supposed to analyze a YouTube Short end-to-end: download → frames → vision description → 27B synthesis → Telegram reply. Each layer can look "fine" while the user still gets *"I cannot watch YouTube"*.

### Done checklist (written before fixing)

1. [ ] yt-dlp downloads without HTTP 403
2. [ ] Frames extracted; vision bridge describes them
3. [ ] Synthesis runs on the Qwen 27B path (not a direct refuse)
4. [ ] Reply analyzes content; does not claim it cannot watch
5. [ ] Vault / journal shows a substantive assistant turn

### Round log

```
Round 1 — FIX: wire Qwen vision bridge like the Gemma path
Round 1 — EVAL:
  - synthesis process runs
  - reply still: "I cannot directly access or view…"
  → NOT_DONE (checklist #4 fails)

Round 2 — FIX: strip YouTube URLs from the synthesis prompt + vision-bridge guardrail
Round 2 — EVAL:
  - journal shows vision-bridge lane
  - reply cites what is in the frames / description
  → DONE
```

### What evaluation looked for (PASS patterns)

From `references/hermes-telegram.md`:

- `Vision: True (bridge via …)`
- `yt-dlp: using JS runtime node…`
- `vision-bridge lane: synthesis from vision description`
- reply text that is actual analysis, not a refuse

### What NOT to claim

- Do not say "fixed" after only editing a file or restarting a unit
- Do not treat "service is active" as proof the user goal passed
- Do not invent PASS log lines you did not see

### How to reuse

Copy the checklist template in `references/hermes-telegram.md`, rewrite success criteria for *your* bot/pipeline, then run `/fix-evaluate-loop` with that checklist in the prompt.
