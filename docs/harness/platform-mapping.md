# Mapping kstack to your harness

kstack is written in plain Agent Skills terms. A few capabilities vary by harness. Read this once per session, then map each generic capability to what your harness offers. `<kstack>` means the folder that holds `skills/` and `docs/`.

The rule throughout: if your harness has no equivalent, do the step yourself and say so. Never invent a field or value the tool schema rejects.

## Tools

| kstack term | Map to |
| --- | --- |
| Spawn a subagent | Your harness's subagent or agent tool. If it has none, run the delegated step yourself, one after another. |
| Ask a structured question | Your harness's structured-question tool. If it has none, ask in chat with numbered options. |
| Todo list | Your harness's todo tool. If it has none, keep the list in your reply and update it at each phase. |
| Run another skill (`/name` or "the **name** skill") | `Read` `<kstack>/skills/<name>/SKILL.md` and follow it, if your harness does not auto-load the skill by name. |
| Search files | Your harness's search tools, or a shell with `rg` when those are absent. |

## Subagents

| kstack term | Map to |
| --- | --- |
| `kid-agent` | A general subagent whose prompt starts with "Read `<kstack>/skills/kid-mode/SKILL.md` and its worker.md in full before any work." If not registered by name, spawn a general agent with that brief. |
| `comment-reviewer` | A read-only subagent. Constrain it to read and search tools where possible, and check that it made no edits afterward. |
| Read-only worker | A subagent restricted to read tools, or a general one told not to edit, with a `git status` check after. |
| Isolated workspace | A separate worktree or checkout when available; otherwise a distinct output path. Name the branch or commit. |
| Background worker | Run in the background when supported; otherwise sequentially. Always collect the result before proceeding. |
| Resume a worker | Prefer a fresh subagent with the original brief, later directives, and the prior report. Resume only when the work needs state that lives in the old agent. |

kstack pins no model. Where your harness lets you choose a model per agent, pick by role: strong models for code, architecture, and judgment; faster models for mechanical edits; diverse models for a review panel. Where it does not, use the platform default. Never invent a model name your harness does not have. If a model name fails, use the closest equivalent, then the calling skill's default, then omit the setting, and say which fallback you used.

## Paths

| kstack term | Map to |
| --- | --- |
| User skills folder | Your harness's user skills directory (for example `~/.copilot/skills/`, `~/.claude/skills/`, or `~/.agents/skills/`). |
| Project skills folder | Your harness's project skills directory (for example `.github/skills/`, `.claude/skills/`, or `.agents/skills/`). |
| Session transcripts | Read only the active workspace's session records. If your harness exposes no transcript reader, work from what it does expose and say so. |

## Harness-only features

Some steps reference capabilities that only some harnesses have, such as built-in automations, cloud agents, bot reviewers, or a built-in PR tool. For each such step:

- If a generic equivalent exists, use it. A built-in PR tool maps to the forge CLI your harness provides, such as `gh pr create`. That is not a skip.
- Bot review comments on a PR are ordinary review threads; triage them with the forge command the step gives.
- If no equivalent exists, put one line in your reply: `Skipped: <step>. <reason>.` Then go on to the next step. Do not stop, ask, or retry. When a later step needs something the skipped step would have made, leave a placeholder and name it in that line.
