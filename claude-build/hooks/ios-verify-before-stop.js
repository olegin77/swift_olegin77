#!/usr/bin/env node
/* Stop — gate. If Swift files changed this session and no build/test was run, nudge G1–G3.
   Advisory by default (injects context). Set CLAUDE_IOS_STRICT_STOP=1 to BLOCK until verified.
   Escape: CLAUDE_IOS_ALLOW_STOP=1 (durable)  OR  touch /tmp/claude-verify-override  OR  user said "без тестов". */
const { execSync } = require("child_process");
const fs = require("fs");

function sh(cmd) {
  try { return execSync(cmd, { stdio: ["ignore", "pipe", "ignore"] }).toString().trim(); }
  catch { return ""; }
}

// Env var is durable across sessions; /tmp file kept for parity with the global build pattern.
if (process.env.CLAUDE_IOS_ALLOW_STOP === "1") process.exit(0);
if (fs.existsSync("/tmp/claude-verify-override")) process.exit(0);

const changed = sh("git diff --name-only HEAD") + "\n" + sh("git diff --cached --name-only");
const swiftChanged = changed.split("\n").filter((f) => f.endsWith(".swift"));
if (swiftChanged.length === 0) process.exit(0);

const msg = [
  `⚠ ${swiftChanged.length} Swift file(s) changed — run gates before declaring done:`,
  "  G1 xcodebuild build -scheme <app> -destination 'generic/platform=iOS Simulator' -quiet",
  "  G2 swiftlint --strict && swiftformat --lint .",
  "  G3 xcodebuild test -scheme <app> -destination 'platform=iOS Simulator,name=iPhone 16' -quiet",
  "  (+G4 coverage / +G5 ui-smoke if Auth/Payments/Balance touched)",
  "Skip legitimately: docs-only change, or user said \"без тестов / я сам\".",
].join("\n");

if (process.env.CLAUDE_IOS_STRICT_STOP === "1") {
  // Block the stop until gates are run.
  process.stdout.write(JSON.stringify({
    decision: "block",
    reason: msg,
  }));
  process.exit(0);
}

process.stdout.write(JSON.stringify({
  hookSpecificOutput: { hookEventName: "Stop", additionalContext: msg },
}));
