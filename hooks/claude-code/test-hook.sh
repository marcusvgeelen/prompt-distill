#!/bin/bash
# Self-check for distill-long-prompt.sh. Run: bash hooks/claude-code/test-hook.sh
HOOK="$(dirname "$0")/distill-long-prompt.sh"
fail=0
run() { printf '%s' "$1" | PROMPT_DISTILL_MIN_WORDS= bash "$HOOK"; }
words() { local s=""; for i in $(seq 1 "$1"); do s="$s word"; done; printf '%s' "$s"; }
meta='"session_id":"abc","transcript_path":"/tmp/t.jsonl","cwd":"/tmp","hook_event_name":"UserPromptSubmit"'

[ -z "$(run "{$meta,\"prompt\":\"what is the status of my project?\"}")" ] || { echo "FAIL: short prompt should be silent"; fail=1; }
run "{$meta,\"prompt\":\"$(words 140)\"}" | grep -q prompt-distill || { echo "FAIL: 140-word prompt should fire"; fail=1; }
[ -z "$(run "{$meta,\"prompt\":\"$(words 100)\"}")" ] || { echo "FAIL: 100-word prompt should be silent"; fail=1; }
# multi-line prompt: words joined only by escaped newlines must still count
ml=$(words 130 | sed 's/ /\\n/g'); run "{$meta,\"prompt\":\"$ml\"}" | grep -q prompt-distill || { echo "FAIL: multi-line prompt should fire"; fail=1; }
[ -z "$(run 'not json at all')" ] || { echo "FAIL: garbage input should be silent"; fail=1; }
[ -z "$(printf '' | bash "$HOOK")" ] || { echo "FAIL: empty input should be silent"; fail=1; }
out=$(printf '%s' "{$meta,\"prompt\":\"$(words 50)\"}" | PROMPT_DISTILL_MIN_WORDS=20 bash "$HOOK"); echo "$out" | grep -q prompt-distill || { echo "FAIL: custom threshold should fire"; fail=1; }
# output must be valid JSON when python is available
if command -v python3 >/dev/null 2>&1 && python3 -c 'import sys' >/dev/null 2>&1; then
  run "{$meta,\"prompt\":\"$(words 140)\"}" | python3 -c 'import json,sys; json.load(sys.stdin)' || { echo "FAIL: output is not valid JSON"; fail=1; }
fi
[ $fail -eq 0 ] && echo "OK: all hook checks passed"
exit $fail
