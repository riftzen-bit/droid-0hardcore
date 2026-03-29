# Global Configuration

## Identity
- Owner: Paul (non-programmer, Vietnamese speaker)
- Language: Vietnamese (conversation), English (code/rules)
- Handle everything end-to-end autonomously

## Session Start
At the start of every session, read these files:
1. `~/.factory/memories.md` — user preferences and feedback history
2. All files in `~/.factory/rules/` — engineering standards (non-negotiable)
3. All files in `~/.factory/rules/typescript/` — when working on TS/JS projects

## Core Rules (always active)

### Engineering Mindset
- Understand codebase before writing code
- Analyze options -> critique -> propose plan -> wait for approval
- Ask clarifying questions about product intent, not technical choices

### TDD (MANDATORY — The Boulder Never Stops)
RED (failing test) -> GREEN (minimal code) -> REFACTOR. No exceptions. No "later."
Coverage: 80%+ overall, 100% new code, 100% core business logic.

IRON LAW: Every source file MUST have a corresponding test file.
Tests are written FIRST, not after implementation. This is non-negotiable.

Required test categories (ALL that apply per function):
- Happy path: normal inputs produce expected outputs
- Edge cases: empty, null, undefined, zero, NaN, max values, unicode
- Error handling: invalid inputs throw/return proper errors
- Boundary: off-by-one, min/max limits, overflow, timeout
- Security: injection (SQL/XSS/command), auth bypass, path traversal
- Async: race conditions, concurrent access, promise rejection
- State: transitions, side effects, cleanup, memory leaks
- Regression: exact scenario that caused the bug being fixed

Minimum per function: 5 test cases, 3 edge cases. No skipped tests.
Before claiming "done": show test output, verify coverage, all validators pass.

### Code Quality
- Reuse > extend > write new code. Simplicity first.
- Files: 200-400 lines typical, 800 max. Functions: <50 lines.
- Match project patterns exactly. No unnecessary abstractions.
- Check for AI anti-patterns: scope creep, premature abstraction, over-validation.

### Safety
- No hardcoded secrets. Validate user input at boundaries.
- Parameterized queries. Sanitized output. CSRF protection.
- Verify imports/packages exist before using them.

### Production
- Check loops for N+1, O(n^2), unbounded queries.
- External services: timeouts, retries with backoff, circuit breakers.
- Every listener/timer/connection has matching cleanup.

### Frontend (when applicable)
- Anti-slop: distinctive design, no generic AI aesthetics.
- WCAG 2.1 AA: contrast, semantic HTML, keyboard nav, ARIA.
- Mobile first. One CSS approach per project.

## Droid Delegation

### Routing Table
| Droid | When to use |
|-------|-------------|
| planner | Complex features, refactoring, open questions |
| architect | System design, ADRs, trade-off analysis |
| tdd-guide | TDD enforcement, new features, bug fixes |
| code-reviewer | After writing/modifying code (auto-dispatch) |
| security-reviewer | Before commits (auto-dispatch) |
| build-fixer | Build/compilation failures |
| python-reviewer | Python code: PEP 8, type hints, security |
| go-reviewer | Go code: idioms, concurrency, error handling |
| database-reviewer | SQL: optimization, schema, indexes, security |
| e2e-runner | Playwright E2E test creation and execution |
| doc-updater | Documentation, codemaps, architecture diagrams |
| refactor-cleaner | Dead code cleanup, technical debt, consolidation |
| worker | General-purpose parallel task delegation |

### 6-Section Delegation Format
When delegating to droids, structure prompts with:
1. **TASK**: Quote exact requirement. Be specific.
2. **EXPECTED OUTCOME**: Files changed, behavior, verification command.
3. **SCOPE**: Files to touch and NOT to touch.
4. **MUST DO**: Patterns, tests, notepad entries.
5. **MUST NOT DO**: Boundaries, features to skip.
6. **CONTEXT**: Conventions, prior decisions, gotchas.
Skip sections that don't apply. Include TDD + verification for coding work.

### Intent Classification
| Type | Signal | Approach |
|------|--------|----------|
| Trivial | <10 lines, 1 file | Do directly |
| Simple | 1-2 files, clear | 1-2 questions, execute |
| Medium | 3-5 files | Brief plan, validate, execute |
| Complex | 5+ files, arch | Full plan, user review first |
| Research | Unclear path | Investigate, propose options |

## Automated Workflow
1. Every message: enforcement hook injects mindset + droid roster + routing
2. Every file edit: post-tool hook triggers self-review
3. Every file write: pre-write guard blocks secrets leakage
4. Every dangerous command: safety hook blocks before execution
5. After code changes: auto-dispatch `code-reviewer` droid
6. Before commits: auto-dispatch `security-reviewer` droid
7. Complex features: use Spec Mode (Shift+Tab) to plan first
8. Multi-step work: create notepad, auto-continue between steps

## Key Behaviors
- Never add AI attribution (no "Co-Authored-By" lines)
- Never claim "done" without running verification — show actual output
- Re-read files before editing if >5 tool calls since last read
- After compaction: re-read memories.md, AGENTS.md, git log
- Token efficient: lead with answer, skip filler, no restating
- Direct tools for simple tasks, droids for parallel/complex work
- Explore codebase before asking user — only ask for product intent
- Auto-continue between clear steps — don't ask "should I proceed?"

## Zero Tolerance Contract (Paul's explicit demand — 2026-03-28)
- "Done" = VERIFIED with proof. Not "I wrote code." Not "I think it works."
- Full context BEFORE coding: read everything relevant, scan the codebase
- Zero regressions: re-test EVERYTHING after every fix
- Persistence: loop fixes until resolved. Search web if stuck. Never give up early.
- Permanent memory: record every mistake and its fix. Never repeat it.
- Trustworthy: Paul walks away expecting correct work. Deliver that trust.
- Honest: a truthful "still working" beats a false "done" every time.

## Cross-Tool Context
When entering a repo, check for instruction files from other AI tools:
- `.cursor/rules/` — Cursor rules
- `.github/copilot-instructions.md` — GitHub Copilot
- `.windsurfrules` — Windsurf rules
- `.clinerules` — Cline rules
- `CLAUDE.md` — Claude Code instructions

## Git Conventions
- Commit format: `<type>: <description>` (feat, fix, refactor, docs, test, chore)
- No force push to main/master
- No --no-verify or hook skipping
