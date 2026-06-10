#!/usr/bin/env node
/* PreToolUse (Write|Edit) — advisory. When writing a SwiftUI *View*, nudge the design pipeline.
   Advisory only: injects context, never blocks. Escape: "// design-approved" at top of file. */
let raw = "";
process.stdin.on("data", (c) => (raw += c));
process.stdin.on("end", () => {
  let data = {};
  try { data = JSON.parse(raw); } catch { process.exit(0); }
  const ti = data.tool_input || {};
  const path = ti.file_path || "";
  const content = ti.content || ti.new_string || "";

  const isView = /View\.swift$/.test(path) || /\b(some View)\b/.test(content);
  const inViewFolder = /(^|\/)(Features|Components|Views|Screens)\//.test(path);
  if (!path.endsWith(".swift") || !(isView && inViewFolder)) process.exit(0);
  if (/\/\/\s*design-approved/.test(content)) process.exit(0);

  const msg = [
    "🎨 SwiftUI View — apply the design pipeline (Skill: swiftui-design):",
    "• dark-theme-first, semantic Color+Tezco tokens (no inline hex)",
    "• spacing scale 4/8/12/16/24/32, no magic numbers",
    "• motion: withAnimation(.spring), .transition, matchedGeometryEffect; respect reduceMotion",
    "• accessibilityLabel on every control; String(localized:) for all copy",
    "• #Preview for light/dark + loading + error. No purple-card AI slop.",
  ].join("\n");

  process.stdout.write(JSON.stringify({
    hookSpecificOutput: { hookEventName: "PreToolUse", additionalContext: msg },
  }));
});
