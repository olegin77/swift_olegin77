# Safety Rules (enforced by hooks)

## Secrets / signing material — `ios-secret-guard.py` (PreToolUse, blocking)
Never read, write, or print: `*.p8`, `*.p12`, `*.cer`, `*.mobileprovision`, `.env*`, `GoogleService-Info.plist`, `secrets.{json,yaml,xcconfig}`, keystores. Even "just to check" leaks into context/logs.
Bypass (only with explicit user OK): `CLAUDE_ALLOW_SECRETS=1`.

## Destructive commands
Confirm before anything non-reversible: `rm -rf` on real paths, `git reset --hard`, `git push --force` (use `--force-with-lease`), `git clean -fdx`, deleting simulators/derived data without backup.
`settings.json` denies `git push --force*` and `rm -rf /*` outright.

## Test muting — never silence a failing test
No adding `XCTSkip`, `XCTSkipIf`, `@available`-emptying, `.skip`, or comment-out to make a gate green. A red test is a finding. Legitimate skip needs a tracked issue link + reason.

## Project-config edits
`*.pbxproj` edits are denied by default (easy to corrupt). Use Xcode or `xcodegen`; if a manual edit is truly needed, surface to the user first.

## Output hygiene
Never echo API keys, JWTs, or tokens into chat/logs. If one appears in tool output, treat it as leaked: tell the user to rotate it.
