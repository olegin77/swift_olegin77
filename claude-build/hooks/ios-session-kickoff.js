#!/usr/bin/env node
/* SessionStart — iOS Swift Build. Prints branch + reminds of the Conductor loop. Portable. */
const { execSync } = require("child_process");

function sh(cmd) {
  try { return execSync(cmd, { stdio: ["ignore", "pipe", "ignore"] }).toString().trim(); }
  catch { return ""; }
}

const branch = sh("git rev-parse --abbrev-ref HEAD") || "(no git)";
const dirty = sh("git status --porcelain");
const dirtyCount = dirty ? dirty.split("\n").length : 0;
const last = sh("git log -1 --pretty=%s 2>/dev/null");
const hasSwiftLint = sh("command -v swiftlint") ? "✓" : "✗ (brew install swiftlint)";
const hasXcodebuild = sh("command -v xcodebuild") ? "✓" : "✗ (install Xcode)";

const lines = [
  "📱 iOS Swift Build — Conductor loop active",
  `🌿 ${branch} · ${dirtyCount} uncommitted` + (last ? ` · last: ${last}` : ""),
  `🛠  xcodebuild ${hasXcodebuild} · swiftlint ${hasSwiftLint}`,
  "🎼 Fable plans → Opus executes → Fable verifies. Feature ≥2 files → /workflow ios-feature",
];

process.stdout.write(JSON.stringify({
  hookSpecificOutput: { hookEventName: "SessionStart", additionalContext: lines.join("\n") },
}));
