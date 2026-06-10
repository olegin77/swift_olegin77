#!/usr/bin/env node
/* PostToolUse (Write|Edit|MultiEdit) — run SwiftFormat + SwiftLint on the edited .swift file.
   Advisory: reports violations as context, never blocks. No-op if tools/file absent. */
const { execSync } = require("child_process");
const fs = require("fs");

let raw = "";
process.stdin.on("data", (c) => (raw += c));
process.stdin.on("end", () => {
  let data = {};
  try { data = JSON.parse(raw); } catch { process.exit(0); }
  const ti = data.tool_input || {};
  const path = ti.file_path || "";
  if (!path.endsWith(".swift") || !fs.existsSync(path)) process.exit(0);

  const have = (bin) => {
    try { execSync(`command -v ${bin}`, { stdio: "ignore" }); return true; } catch { return false; }
  };
  const out = [];

  if (have("swiftformat")) {
    try { execSync(`swiftformat "${path}"`, { stdio: "ignore" }); out.push("swiftformat: applied"); }
    catch { out.push("swiftformat: skipped"); }
  }
  if (have("swiftlint")) {
    try {
      execSync(`swiftlint lint --quiet "${path}"`, { stdio: ["ignore", "pipe", "pipe"] });
      out.push("swiftlint: clean");
    } catch (e) {
      const v = ((e.stdout || "").toString() + (e.stderr || "").toString()).trim().split("\n").slice(0, 8).join("\n");
      out.push("swiftlint violations:\n" + v);
    }
  }

  if (out.length) {
    process.stdout.write(JSON.stringify({
      hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: out.join("\n") },
    }));
  }
});
