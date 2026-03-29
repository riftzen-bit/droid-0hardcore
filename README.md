# droid-0hardcore

Hardcore configuration for [Factory Droid](https://factory.ai) — zero-tolerance hooks, TDD enforcement, AI comment detection, write-guard, secrets blocking, and more.

Inspired by [oh-my-opencode](https://github.com/code-yeongyu/oh-my-openagent)'s 46-hook architecture, adapted for Factory's shell hook system.

## What's Inside

### Hooks (6 files)

| Hook | Event | What it does |
|------|-------|-------------|
| `remind.sh` | UserPromptSubmit | Injects TDD rules, anti-laziness protocol, droid roster, intent routing, zero-tolerance contract on every message. Auto-detects project language, framework, test runner, package manager, git context. |
| `post-tool.sh` | PostToolUse (*) | TDD violation detection, write-before-read guard, console.log/print/fmt.Print detection, AI comment pattern detection, empty task response detection, execute error detection, context degradation warning. Uses JSON `additionalContext` so Droid actually sees warnings. |
| `stop-guard.sh` | Stop | Pre-stop verification checklist. Blocks first stop attempt (exit 2), allows second (prevents infinite loop via `stop_hook_active`). |
| `pre-write-guard.sh` | PreToolUse (Edit/Create) | Blocks hardcoded secrets: AWS keys, OpenAI keys, GitHub PATs, GitLab tokens, Slack tokens, private keys, JWTs, passwords. Blocks writes to .env/.ssh/.gnupg. |
| `pre-compact.sh` | PreCompact | Recovery instructions for context compaction. |
| `safety-check.sh` | PreToolUse (Execute) | Safety gate for shell commands (disabled by default). |

### Rules (14 files)

Numbered for load order. Covers: engineering mindset, workflow, code quality, testing, safety, production readiness, frontend, self-optimization, agent discipline, notepad system, auto-continue, test enforcement, context modes, zero-tolerance contract.

### Config

| File | Purpose |
|------|---------|
| `AGENTS.md` | Core identity, rules summary, droid delegation, zero-tolerance contract |
| `memories.md` | User preferences, feedback history, lessons learned |
| `settings-template.json` | Hook wiring for Factory settings.json (no secrets) |

## Installation

```bash
# Clone
git clone https://github.com/riftzen-bit/droid-0hardcore.git
cd droid-0hardcore

# Copy hooks
cp hooks/*.sh ~/.factory/hooks/
chmod +x ~/.factory/hooks/*.sh

# Copy rules
mkdir -p ~/.factory/rules
cp rules/*.md ~/.factory/rules/

# Copy config
cp AGENTS.md ~/.factory/
cp memories.md ~/.factory/

# Merge hooks into your settings.json
# Open ~/.factory/settings.json and add the "hooks" section from settings-template.json
```

Then restart Droid. Hooks take effect on next session.

## Key Design Decisions

1. **PostToolUse uses JSON `additionalContext`** — plain stdout only goes to transcript, not to Droid. This was a critical bug we discovered and fixed.
2. **PostToolUse matcher is `*`** — fires on ALL tools (Read, Execute, Task, etc.), not just Edit/Create.
3. **Stop hook uses `stop_hook_active` check** — blocks first stop (exit 2) to force verification, allows re-fire (exit 0) to prevent infinite loop.
4. **Pre-write-guard uses `grep -P --`** — the `--` prevents patterns starting with `-` from being parsed as grep options.
5. **remind.sh fires on UserPromptSubmit** — Factory injects stdout as context, so Droid sees all enforcement rules every message.

## Tested

All hooks verified with:
- Syntax check (`bash -n`)
- Mock data functional tests (26 test cases)
- Real Factory session integration tests (hooks fire, Droid receives warnings)
- Edge cases: malformed JSON, empty input, unicode paths, false positive prevention
- Security: secrets scan on all files before push

## License

Use however you want. No warranty.
