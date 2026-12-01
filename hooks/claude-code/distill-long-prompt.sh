#!/bin/bash
# Optional Claude Code hook (UserPromptSubmit) for the prompt-distill skill.
#
# What it does: counts the words in the prompt you just sent. At or above the threshold it adds
# one line of context telling Claude to run the prompt-distill skill first. Below it, it does
# nothing. It reads only the hook input on stdin, writes nothing to disk and makes no network
# calls. A hook cannot change your prompt; it can only add context.
#
# Threshold: 120 words by default. Override with the PROMPT_DISTILL_MIN_WORDS environment variable.
THRESHOLD="${PROMPT_DISTILL_MIN_WORDS:-120}"

# shortcut: counts the words of the whole hook input (a small JSON object whose bulk is the
# prompt) instead of parsing JSON, so the hook needs no Python, Node or jq. The other fields add
# a few words, which is noise next to a 120-word threshold. Escaped newlines (\n) are turned
# into spaces first so multi-line prompts are counted correctly.
WORDS=$(sed 's/\\n/ /g; s/\\t/ /g' | wc -w | tr -d ' ')

if [ "${WORDS:-0}" -ge "$THRESHOLD" ] 2>/dev/null; then
  printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"This prompt is long (about %s words). Before acting on it, use the prompt-distill skill and work from its brief: later self-corrections replace earlier statements, additions combine, pasted material stays intact."}}\n' "$WORDS"
fi
exit 0
