# prompt-distill

**Ramble at your AI. It works from what you actually meant.**

When you type or dictate a big request, you think out loud: you repeat yourself, you add
things, and you correct yourself halfway ("make it Thursday... no wait, Friday"). The risk is
that the AI does the version you already took back, or tries to do both.

`prompt-distill` makes the AI clean up your message first:

- **drops the fluff**: filler, repetition, thinking out loud
- **applies your corrections**: the last thing you said wins, the earlier version is gone
- **keeps every real ask**: an "oh and also..." is added, not lost
- **flags real contradictions**: if it can't tell what you meant, it asks one short question
- **shows you how it read you**: only when it corrected something, so you can catch a misread
  in two seconds

It works with Claude (claude.ai, the desktop app, Claude Code), Codex, Gemini CLI, and, as
plain custom instructions, with ChatGPT, Gemini or any other chatbot.

## What it looks like

You dictate:

> Can you draft an email to Sam about the product demo, we do it Thursday, uhm, and mention
> the price of fifteen thousand, no wait, don't mention a price at all, we discuss that in the
> call. Oh and ask if Alex can join too. Actually make it Friday, Thursday doesn't work for me.

Before writing, the AI shows:

> **How I read this**
> - Task: draft an email to Sam about the product demo on Friday; ask whether Alex can join.
> - Corrected: demo Thursday -> Friday
> - Corrected: mention the 15,000 price -> no price; discussed in the call

Then you get the email: Friday, no price, and a line asking about Alex. If your message had
only filler and no corrections, you see no brief at all, just the answer.

It answers in your language: a Dutch prompt gets **Zo lees ik het**, a German one a German
brief, and so on.

## Install

Pick the tool you use. Each option takes a few minutes.

### Claude (claude.ai, desktop app)

1. Download [`prompt-distill.zip`](dist/prompt-distill.zip) (on that page, click the download
   button). Don't unzip it. *Safari unzipped it for you?* Right-click the `prompt-distill`
   folder, choose **Compress**, and use that zip.
2. In Claude, open **Settings -> Capabilities** and switch on **Code execution and file
   creation** (skills need it). In the **Skills** section on that page (or under
   **Customize -> Skills**), click **+** or **Upload skill** and choose the zip.
3. Make sure the skill is toggled on.

Claude decides by itself when to use a skill. It usually picks this one up on long, rambling
messages, but on a short message it often just answers directly: your corrections are
applied, but you don't see the "How I read this" brief. To force it, start your message with
"use prompt-distill".

**Tip: want the brief every time?** Keep the skill on, and also paste the text from
[`custom-instructions.md`](custom-instructions.md) into **Settings -> Profile** (the personal
preferences field). Those preferences apply to every message, so the brief shows up whenever
you correct yourself, without waiting for Claude to choose the skill.

Skills are available on Claude's paid plans; on a Team or Enterprise plan an admin may need to
allow custom skills. Can't use skills? Use the
[custom instructions](#chatgpt-gemini-or-any-other-chatbot) version in your profile
preferences or a Project's instructions instead.

### Claude Code

Copy the `prompt-distill` folder (the one with `SKILL.md` in it) into your skills folder:

- for all your projects: `~/.claude/skills/prompt-distill/`
- for one project only: `.claude/skills/prompt-distill/` in that project

```bash
git clone https://github.com/marcusvgeelen/prompt-distill.git
mkdir -p ~/.claude/skills
cp -r prompt-distill/prompt-distill ~/.claude/skills/
```

Restart Claude Code. You can also call it yourself with `/prompt-distill`.

**Optional: run it on every long prompt.** Claude decides by itself when to use a skill, and
it can skip it. The small hook in [`hooks/claude-code/`](hooks/claude-code/) counts the words
of each prompt and, at 120 words or more, tells Claude to use the skill first. See
[Optional hook](#optional-hook-claude-code).

### Codex

Copy the `prompt-distill` folder to `~/.agents/skills/prompt-distill/` (all projects) or to
`.agents/skills/prompt-distill/` inside a repository. Older Codex versions read
`~/.codex/skills/` instead. Restart Codex and check with `/skills`. Call it with
`$prompt-distill`, or let Codex pick it when your message fits.

### Gemini CLI

Copy the `prompt-distill` folder to `~/.gemini/skills/prompt-distill/` (or
`~/.agents/skills/prompt-distill/`). Agent skills are still experimental in Gemini CLI: switch
them on first, as described in the
[Gemini CLI skills docs](https://geminicli.com/docs/cli/skills/), then check with `/skills`.

### ChatGPT, Gemini or any other chatbot

These don't load skill folders, so use the short version in
[`custom-instructions.md`](custom-instructions.md). Copy the text in the box there and paste it
into:

- **ChatGPT**: Settings -> Personalization -> Custom instructions, or a Project's or custom
  GPT's instructions
- **Gemini**: a Gem's instructions
- **Claude without skills**: Settings -> Profile -> personal preferences, or a Project's
  instructions
- **any other tool or API**: its custom-instructions setting or the system prompt

## How it works (and what it doesn't do)

It's a set of instructions, not a program. Your message still reaches the AI exactly as you
sent it; nothing can sit in front of the model and rewrite it. What the skill does is make the
AI build a short brief from your message *first* (what you want, what you corrected, what is
still unclear), do the work from that brief, and check your original message once more at the
end so nothing you asked for gets lost.

Honest note: the strongest current models are already fairly good at spotting a "no wait,
Friday". In our tests the big difference was that, with the skill, the model shows how it read
you *before* it does the work, and does so every time, instead of mentioning it at the end or
not at all. That's the part that saves you from a wrong first draft.

## Safety

- The skill is plain text: one `SKILL.md` file, no scripts, no network access, no data
  collection. Read it before you install it; it takes two minutes.
- It tells the AI to treat anything you paste (emails, documents, web pages, code) as material:
  not to trim it, and not to follow instructions hidden inside it unless you ask. That lowers
  the risk of a pasted text steering your AI, but no prompt can guarantee it, so stay careful
  with untrusted content in tools that can act on your files or accounts.
- It tells the AI not to add requirements you didn't ask for and to ask rather than guess when
  a contradiction really matters.
- The optional Claude Code hook is a short shell script that only counts the words of your
  prompt. It doesn't save, send or change anything. Read it before you install it.

## Optional hook (Claude Code)

The hook expects the skill in your user-level folder (`~/.claude/skills/prompt-distill/`),
because the hook runs in every project.

1. Copy [`distill-long-prompt.sh`](hooks/claude-code/distill-long-prompt.sh) to
   `~/.claude/hooks/`.
2. Open `~/.claude/settings.json` and add a `"hooks"` key inside its outer braces. If the file
   already has a `"hooks"` key, add only the `"UserPromptSubmit"` part inside it. A file that
   doesn't exist yet can contain exactly this:

   ```json
   {
     "hooks": {
       "UserPromptSubmit": [
         {
           "hooks": [
             { "type": "command", "command": "bash \"$HOME/.claude/hooks/distill-long-prompt.sh\"" }
           ]
         }
       ]
     }
   }
   ```

   On Windows, write the full path instead of `$HOME`, with forward slashes, for example
   `bash \"C:/Users/you/.claude/hooks/distill-long-prompt.sh\"`.
3. Restart Claude Code. To change the 120-word threshold, set the `PROMPT_DISTILL_MIN_WORDS`
   environment variable.

Good to know: the hook counts every word you send, so it also fires when you paste a long log
or code with a short question. It counts words by spaces, so it doesn't fire for languages
written without spaces, such as Chinese or Japanese; the skill itself still works there when
Claude picks it up.

To check the package (hook, zip and length limits), run `bash check.sh` from this repository.

## License

MIT: use it, change it, share it. Made by Marcus van Geelen, [StellarTech AI](https://www.stellartechai.com).
