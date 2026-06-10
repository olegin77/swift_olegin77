# swift_olegin77 — iOS Swift Claude Code Build + Tezco iOS app

A **portable, autonomous Claude Code environment for native iOS / SwiftUI development**, plus the Tezco iOS app source it was built for. Clone it on any Mac, run one script, and you get a fully wired AI engineering setup tuned for Swift.

> **Model doctrine — the Conductor loop:** **Fable 5 plans → Opus 4.8 executes → Fable 5 verifies.**
> Fable's expensive judgement is spent on decomposition and verification; Opus does the token-heavy implementation. See [`claude-build/refs/model-routing.md`](claude-build/refs/model-routing.md).

---

## What's inside

```
swift_olegin77/
├── install.sh                 # one-shot installer → global ~/.claude (with backup)
├── .env.example               # API keys for MCP servers (copy to .env, fill, never commit)
├── .mcp.json.example          # MCP server definitions with ${ENV} placeholders
├── claude-build/              # the portable ~/.claude payload
│   ├── CLAUDE.md              # global iOS doctrine (Conductor loop, MVVM, gates, anti-slop)
│   ├── settings.json          # model routing (Fable default, Opus fallback), hooks, permissions, plugins
│   ├── agents/                # ios-orchestrator(F), swift-engineer(O), swiftui-designer(O),
│   │                          #   ios-verifier(F), ios-code-reviewer(O), ios-security-reviewer(O), ios-test-engineer(O)
│   ├── skills/                # ios-feature, swiftui-design, xctest-coverage
│   ├── hooks/                 # secret-guard, design-first, post-edit-lint, verify-before-stop, session-kickoff
│   ├── workflows/             # ios-feature.mjs — the Conductor loop, runnable as /workflow ios-feature
│   ├── refs/                  # architecture, design, testing, backend-integration, model-routing
│   └── rules/                 # swift-coding, safety
└── app/                       # Tezco iOS app source (SwiftUI, Clean MVVM) + ARCHITECTURE.md + design docs
```

`(F)` = pinned to Fable 5 · `(O)` = pinned to Opus 4.8.

---

## Install on a new machine

```bash
git clone https://github.com/olegin77/swift_olegin77.git
cd swift_olegin77
cp .env.example .env          # then fill in your API keys
bash install.sh               # installs the build into ~/.claude (backs up anything it replaces)
```

The installer:
1. Checks prerequisites (Node, Python, Xcode, SwiftLint, SwiftFormat) and offers brew installs on macOS.
2. Backs up your current `~/.claude` config to `~/.claude/backups/install-<timestamp>/`.
3. Copies `CLAUDE.md`, `settings.json`, agents, skills, hooks, refs, rules, workflows into `~/.claude`.
4. Generates `app/.mcp.json` from your `.env`.
5. Prints the `claude plugin install …` commands for the design/review/docs plugins.

> ⚠️ `install.sh` overwrites the **global** `~/.claude` (this is the chosen install mode). Your previous config is safe in the timestamped backup — restore by copying it back.

### Plugins this build expects

```bash
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
claude plugin marketplace add EveryInc/compound-engineering-plugin
claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill   # design intelligence (SwiftUI stack)
claude plugin install figma@claude-plugins-official        # design-to-code
claude plugin install context7@claude-plugins-official     # live library docs
claude plugin install playwright@claude-plugins-official   # simulator/visual checks
claude plugin install compound-engineering@compound-engineering-plugin
claude plugin install coderabbit@claude-plugins-official   # external AI review
claude plugin install semgrep@claude-plugins-official       # security scan
```

---

## How to use it

Open your iOS project with Claude Code. For any feature/refactor that spans ≥2 files or touches Auth / Payments / Keychain / Network:

```
/workflow ios-feature
```

…and pass the goal as the argument. The workflow runs the three beats automatically:

1. **PLAN** (Fable, `ios-orchestrator`) — decomposes into atomic tasks with file targets + acceptance criteria; stops if a backend endpoint is missing.
2. **EXECUTE** (Opus, `swift-engineer` / `swiftui-designer`) — implements each task in parallel where independent.
3. **VERIFY** (Fable, `ios-verifier`) — checks each task against its criteria, runs gates G1–G5, bounces failures back to a fresh engineer (max 2 bounces), surfaces anything unresolved.

Trivial single-file edits skip the loop. UI work pulls in the design pipeline (`Skill: swiftui-design` + `ui-ux-pro-max`) automatically via the design-first hook.

### Test gates (Verifier + Stop hook enforce)

| Gate | Check |
|------|-------|
| G1 build | `xcodebuild build` → 0 errors |
| G2 lint | `swiftlint --strict` + `swiftformat --lint .` |
| G3 unit | `xcodebuild test` all green |
| G4 coverage | Auth/Payments/Balance ≥ 80% |
| G5 ui-smoke | login → balance → tx history |

Set `CLAUDE_IOS_STRICT_STOP=1` to make the Stop hook **block** until gates run (default is advisory).

---

## Safety

Hooks enforce mechanically:
- **Secrets / signing material** (`*.p8`, `*.p12`, `*.mobileprovision`, `.env`, certs) are never read or printed.
- **Test muting** to silence failures is blocked.
- **Destructive git/shell** is denied or requires confirmation.

API keys live only in `.env` (gitignored). The `.mcp.json.example` ships with `${ENV}` placeholders — no real secrets in the repo.

---

## Notes for this public mirror

- Security-audit documents (`VULNERABILITIES.md`, `AUDIT_REPORT.md`, internal test plans) are **intentionally excluded** — they describe app weaknesses and should not be public.
- Backend host / JWT specifics are replaced with placeholders; set them in a gitignored `.xcconfig` / `.env` per environment.
- This build adapts a private Node/Python global Claude setup down to a lean, self-contained, iOS-tuned payload.

---

## License / ownership

Personal build by **olegin77**. Use at your own discretion.
