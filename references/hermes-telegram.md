# Hermes Telegram — evaluation reference

Use when the task involves `@ScienceLearner_bot`, other Hermes Telegram bots, vision, or YouTube.

## Repo map

| What | Path |
|------|------|
| Bot code | `vietnam-agent-vault/agents/hermes/telegram/telegram_hermes_bot.py` |
| Architecture | `vietnam-agent-vault/agents/hermes/DUAL-SWARM.md` |
| Science prompt | `vietnam-agent-vault/agents/hermes/prompts/qwen/06_science_learner.md` |
| Qwen env | `~/.config/hermes/telegram-qwen-common.env` |
| Science env | `~/.config/hermes/telegram-science-learner.env` |
| Vault traces | `vietnam-agent-vault/agents/hermes/traces/orchestration/orchestration_events_*.jsonl` |

## Services to check

```bash
systemctl --user is-active \
  hermes-telegram-science-learner.service \
  hermes-sidecar-qwen.service \
  hermes-llama-qwen.service \
  hermes-gx10-vision-tunnel.service
```

## Log patterns (PASS)

```
Vision: True (bridge via http://127.0.0.1:18086/... → http://127.0.0.1:8084/...)
yt-dlp: using JS runtime node at ...
youtube: extracted N frame(s) from ...
qwen lane: describing video via vision bridge
vision-bridge lane: synthesis from vision description
sidecar request ... url=http://127.0.0.1:8084/v1/chat/completions
reply ready (...): '<actual analysis, NOT "I cannot watch">'
```

## Log patterns (FAIL)

| Pattern | Likely cause |
|---------|----------------|
| `No supported JavaScript runtime` | yt-dlp needs `--js-runtimes node:...` |
| `HTTP error 403 Forbidden` | yt-dlp without JS runtime |
| `video_too_long` | duration > 90s (or 90.04s slop before fix) |
| `vision-lane: dedicated model` | old code path — should be vision-bridge |
| `I cannot directly access or view` | 27B refusing despite bridge — guardrail/URL strip |
| `404 Not Found` on `:18086` | Gx10 tunnel down or wrong model name |

## Isolated tests

```bash
# yt-dlp + node
/home/bentruong/bin/yt-dlp --js-runtimes 'node:/home/bentruong/.local/bin/node' \
  --no-playlist -f 'best[height<=480]/best' -o /tmp/test-yt/video.%(ext)s \
  'https://youtube.com/shorts/CAfwn4106Z0'

# Recent bot logs
journalctl --user -u hermes-telegram-science-learner.service -n 80 --no-pager

# Vault last turn
tail -5 ~/vietnam-agent-vault/agents/hermes/traces/orchestration/orchestration_events_$(date +%Y-%m-%d).jsonl
```

## Done checklist template (YouTube + Science Learner)

1. yt-dlp downloads without 403
2. Frames extracted; vision bridge describes them on `:18086`
3. Synthesis runs on Qwen 27B `:8084` (not spark-vision direct reply)
4. Assistant reply analyzes content; does not refuse YouTube/eyes
5. Vault logs assistant turn with substantive analysis