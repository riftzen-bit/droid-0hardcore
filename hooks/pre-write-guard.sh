#!/bin/bash
# PreToolUse hook — security guard for file edits
# Blocks secrets leakage and dangerous patterns in file writes

INPUT_JSON=$(cat)
TOOL_NAME=$(echo "$INPUT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_name",""))' 2>/dev/null || echo "")

# Only check file-writing tools
case "$TOOL_NAME" in
  Edit|Create|ApplyPatch) ;;
  *) exit 0 ;;
esac

# Extract content being written
CONTENT=$(echo "$INPUT_JSON" | python3 -c '
import json,sys
d = json.load(sys.stdin).get("tool_input",{})
# Check content, new_str (Factory Edit), and new_string fields
c = d.get("content","") + "\n" + d.get("new_str","") + "\n" + d.get("new_string","")
print(c)
' 2>/dev/null || echo "")

FILE_PATH=$(echo "$INPUT_JSON" | python3 -c '
import json,sys
d = json.load(sys.stdin).get("tool_input",{})
print(d.get("file_path", d.get("path", "")))
' 2>/dev/null || echo "")

# Block writing to sensitive files
case "$FILE_PATH" in
  */.env|*/.env.local|*/.env.production|*/credentials.json|*/.ssh/*|*/.gnupg/*)
    cat <<EOFJ
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Blocked write to sensitive file: $FILE_PATH"
  }
}
EOFJ
    exit 0
    ;;
esac

# Check for hardcoded secrets in content
# NOTE: use grep -P -- "$pattern" to prevent patterns starting with - being parsed as options
SECRET_PATTERNS=(
  "AKIA[0-9A-Z]{16}"
  "sk-[a-zA-Z0-9]{32,}"
  "ghp_[a-zA-Z0-9]{30,}"
  "gho_[a-zA-Z0-9]{30,}"
  "github_pat_[a-zA-Z0-9]{22,}"
  "glpat-[a-zA-Z0-9_-]{20}"
  "xox[bpras]-[a-zA-Z0-9-]+"
  "BEGIN.*PRIVATE KEY"
  "password\s*[:=]\s*['\"][^'\"]{8,}"
  "secret\s*[:=]\s*['\"][^'\"]{8,}"
  "token\s*[:=]\s*['\"][^'\"]{20,}"
  "eyJ[a-zA-Z0-9_-]{20,}\.[a-zA-Z0-9_-]{20,}"
)

for pattern in "${SECRET_PATTERNS[@]}"; do
  if echo "$CONTENT" | grep -qPi -- "$pattern" 2>/dev/null; then
    cat <<EOFJ
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Blocked: content appears to contain hardcoded secrets or credentials"
  }
}
EOFJ
    exit 0
  fi
done

exit 0
