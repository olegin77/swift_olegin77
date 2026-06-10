#!/usr/bin/env python3
"""iOS secret guard (PreToolUse). Blocks reading/writing/printing iOS signing secrets.
Portable: no hardcoded paths. Bypass: CLAUDE_ALLOW_SECRETS=1 in the same session."""
import json
import os
import re
import sys

if os.environ.get("CLAUDE_ALLOW_SECRETS") == "1":
    sys.exit(0)

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)

tool = data.get("tool_name", "")
ti = data.get("tool_input", {}) or {}

# Patterns: Apple signing keys, certs, provisioning profiles, env, service configs.
SECRET_RE = re.compile(
    r"(AuthKey_\w+\.p8|\.p8$|\.p12$|\.cer$|\.mobileprovision$|/\.env$|\.env\.|"
    r"GoogleService-Info\.plist|secrets?\.(json|ya?ml|xcconfig)|\.keystore$)",
    re.IGNORECASE,
)

def blocked(path: str) -> bool:
    return bool(path) and bool(SECRET_RE.search(path))

reason = None
if tool in ("Read", "Edit", "Write", "NotebookEdit"):
    if blocked(ti.get("file_path", "")):
        reason = f"secret/signing file: {ti.get('file_path')}"
elif tool == "Bash":
    cmd = ti.get("command", "")
    if re.search(r"\b(cat|less|more|head|tail|bat|xxd|strings|cp|source|\.)\b", cmd) and SECRET_RE.search(cmd):
        reason = "Bash command touches an iOS secret/signing file"

if reason:
    sys.stderr.write(
        "Secret/signing material blocked: " + reason + "\n"
        "iOS signing keys, certs, provisioning profiles and .env are never read/printed.\n"
        "If genuinely needed: confirm with the user, then re-run with CLAUDE_ALLOW_SECRETS=1.\n"
    )
    sys.exit(2)

sys.exit(0)
