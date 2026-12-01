#!/bin/bash
# Checks the package: hook behaviour, zip in sync with the skill, and the length limits the
# tools enforce. Run from the repository root: bash check.sh
cd "$(dirname "$0")" || exit 1
fail=0

bash hooks/claude-code/test-hook.sh || fail=1

# The claude.ai zip must hold prompt-distill/SKILL.md, identical to the folder copy.
unzip -p dist/prompt-distill.zip prompt-distill/SKILL.md 2>/dev/null | cmp -s - prompt-distill/SKILL.md \
  || { echo "FAIL: dist/prompt-distill.zip is missing prompt-distill/SKILL.md or is out of date"; fail=1; }

# claude.ai rejects skill descriptions over 200 characters; the folder name must match `name`.
desc=$(sed -n 's/^description: //p' prompt-distill/SKILL.md)
[ "${#desc}" -le 200 ] || { echo "FAIL: description is ${#desc} characters (max 200)"; fail=1; }
grep -q '^name: prompt-distill$' prompt-distill/SKILL.md || { echo "FAIL: name must be prompt-distill"; fail=1; }

# ChatGPT's custom instructions field holds 1,500 characters.
box=$(sed -n '/^```text$/,/^```$/p' custom-instructions.md | sed '1d;$d')
[ "${#box}" -le 1500 ] || { echo "FAIL: custom instructions are ${#box} characters (max 1500)"; fail=1; }

[ $fail -eq 0 ] && echo "OK: package checks passed (description ${#desc}/200, custom instructions ${#box}/1500)"
exit $fail
