# kstack

A skill stack for rigorous AI-assisted engineering, built to be **model- and platform-neutral**.

kstack is a fork and rework of [pstack](https://github.com/backnotprop/pstack) by Lauren Tan (poteto). It keeps the engineering discipline, the playbooks, and the 24 principles, and removes every hard dependency on a specific model, vendor, or agent harness. The result is a plain folder of [Agent Skills](https://agentskills.io) that any agent reading `SKILL.md` files can use.

> The goal is not to maximize lines of code. It is to write less, but higher quality. If you want to go fast, go deep first.

## What changed from pstack

1. **Model-neutral.** No model names, model slugs, reasoning levels, model config files, or setup step. Roles (code, judgment, review) pick a model if the platform offers one, otherwise the platform default. Multi-model review is an optional enhancement, not a requirement.
2. **Platform-neutral.** No Cursor-only commands, cloud agents, plugin marketplaces, harness-specific paths, or built-in tool names. Every capability is described generically with a fallback: if your platform has no subagent tool, do the step yourself; if it has no structured-question tool, ask in chat.
3. **Entry point renamed.** `poteto-mode` → [`kid-mode`](skills/kid-mode/SKILL.md), `poteto-help` → [`kid-help`](skills/kid-help/SKILL.md), `poteto-agent` → [`kid-agent`](agents/kid-agent.md).
4. **Dropped** `setup-pstack` (model configuration) and `make-bot-ui` (Grok-specific).
5. **Kept** all 24 principles and all 22 playbooks, with platform-specific steps rewritten.

## Install

kstack is a folder of `skills/<name>/SKILL.md`. Copy the `skills/` folder into your platform's skills directory, or point your platform's skill installer at this repo. Any agent that reads `SKILL.md` files can use it.

No plugin, CLI login, model config, or external service is required. See the **Platform notes** section in [`kid-mode`](skills/kid-mode/SKILL.md) for how to map the few capabilities that vary by platform.

### Install script

`install.sh` copies the skills into a harness's skill folder and can optionally register the two subagents. It is idempotent: existing files are skipped unless `--force` is given.

```bash
git clone https://github.com/KidLau/kstack.git && cd kstack
./install.sh                 # GitHub Copilot, user folder (~/.copilot/skills/)
./install.sh --agents        # also register kid-agent + comment-reviewer
./install.sh --help          # all options
```

Options:

| Flag | Meaning |
|---|---|
| `--harness copilot\|claude\|codex` | Target harness (default `copilot`) |
| `--agents` | Also install subagents (`*.agent.md` for Copilot, `*.md` for Claude) |
| `--project` | Install into the current repo instead of the user folder |
| `--force` | Overwrite existing skills/agents of the same name |

Install locations:

| Harness | User skills | Project skills | User agents |
|---|---|---|---|
| Copilot | `~/.copilot/skills/` | `.github/skills/` | `~/.copilot/agents/*.agent.md` |
| Claude | `~/.claude/skills/` | `.claude/skills/` | `~/.claude/agents/*.md` |
| Codex | `~/.agents/skills/` | `.agents/skills/` | n/a |

You can also copy manually: clone the repo and copy its `skills/` directory into any of the skill folders above. The whole stack works from the folder alone.

### Copilot notes

- All 57 skills have valid frontmatter for Copilot (`name` matches the directory, lowercase + hyphens only). They load without error.
- Every skill sets `disable-model-invocation: true`, so Copilot loads them only when you type `/skill-name`. Start tasks with `/kid-mode`, which routes to the rest. To let Copilot auto-load skills by relevance, remove that line from the skills you want automatic.
- `agents/` is not consumed by Copilot directly. Use `--agents` to convert the two definitions into `.agent.md` files under `~/.copilot/agents/`. Without them, `kid-mode` falls back to a general-purpose subagent, so the stack still works.
- `typescript-best-practices` carries a `paths:` field from Cursor. Copilot ignores it; the skill still loads.

## Get started

1. Use `/kid-mode` at the start of any task that needs rigor.
2. Give it a goal, a **done check** the machine can run and that can fail, and what must not break.
3. Not sure which skill fits? Type `/kid-help`.

A good prompt:

```
/kid-mode add a --json flag to the order lookup command.
Done means: `npm test` passes and `order --json 42` prints valid JSON with the fields id, total, status.
Keep: the existing human-readable output unchanged.
```

## How it works

`/kid-mode` reads the request, matches it to a playbook, copies the playbook's steps verbatim into the todo list, and routes to the other skills as the steps fire. Long or unattended work keeps a decision trail via `/show-me-your-work`.

- **Understand before you touch.** `/how`, `/why`, `/teach`, `/recall`.
- **No first-draft designs.** `/architect`, `/arena`, `/interrogate`, `/blast-radius`, `/figure-it-out`.
- **Build and clean.** `/tdd`, `/unslop`, `/no-comments`, `/technical-writing`, `/typescript-best-practices`.
- **Verify against the real artifact.** `/create-verification-skill`, `/create-formal-verification-skill`, `/benchmark-checklist`, and the `principle-prove-it-works` rule.
- **Ship and iterate.** the Babysit/Shipping playbooks, `/reflect`, `/correct`, `/automate-me`.

## Skills

Entry and guidance:

| Skill | Use it when |
|---|---|
| [`kid-mode`](skills/kid-mode/SKILL.md) | default entry point for any non-trivial task |
| [`kid-help`](skills/kid-help/SKILL.md) | you're new to kstack or unsure which skill fits |
| [`in-your-own-words`](skills/in-your-own-words/SKILL.md) | you want the agent to restate the goal before it starts |
| [`sharpen`](skills/sharpen/SKILL.md) | you want a prompt made deeper, not bigger |
| [`reframe`](skills/reframe/SKILL.md) | you can't name what you're building yet |

Understand:

| Skill | Use it when |
|---|---|
| [`how`](skills/how/SKILL.md) | walk through how code works |
| [`why`](skills/why/SKILL.md) | find the reason behind a decision, from the record |
| [`teach`](skills/teach/SKILL.md) | understand a change or subsystem, explained plainly |
| [`recall`](skills/recall/SKILL.md) | rebuild recent working context |
| [`ketchup`](skills/ketchup/SKILL.md) | catch up on what changed in this chat |
| [`ketchup-video`](skills/ketchup-video/SKILL.md) | catch up as a short subtitled video (optional) |
| [`bro`](skills/bro/SKILL.md) | restate the last message in plain words |

Design and review:

| Skill | Use it when |
|---|---|
| [`architect`](skills/architect/SKILL.md) | settle types and module shape before code |
| [`arena`](skills/arena/SKILL.md) | several candidates at one brief, merge the best |
| [`swarm`](skills/swarm/SKILL.md) | parallel workers across slices or a race |
| [`interrogate`](skills/interrogate/SKILL.md) | adversarial review, keeping only proven findings |
| [`blast-radius`](skills/blast-radius/SKILL.md) | what a small change could break |
| [`figure-it-out`](skills/figure-it-out/SKILL.md) | no playbook fits; design a rigorous run |
| [`statechart`](skills/statechart/SKILL.md) | check a TLA+ model and draw it as a statechart (needs local TLA+/TLC) |

Build, clean, verify:

| Skill | Use it when |
|---|---|
| [`tdd`](skills/tdd/SKILL.md) | fix a bug test-first |
| [`unslop`](skills/unslop/SKILL.md) | remove AI tells from prose |
| [`technical-writing`](skills/technical-writing/SKILL.md) | docs, RFCs, READMEs, PR descriptions, commit messages |
| [`no-comments`](skills/no-comments/SKILL.md) | strip comments before review |
| [`typescript-best-practices`](skills/typescript-best-practices/SKILL.md) | reading or editing TypeScript |
| [`create-verification-skill`](skills/create-verification-skill/SKILL.md) | generate a scripted way to drive the app |
| [`maintain-verification-skill`](skills/maintain-verification-skill/SKILL.md) | fix a drifted verification skill |
| [`create-formal-verification-skill`](skills/create-formal-verification-skill/SKILL.md) | verify a race or invariant tests can't reach |
| [`maintain-formal-verification-skill`](skills/maintain-formal-verification-skill/SKILL.md) | update formal verification after code changed |
| [`benchmark-checklist`](skills/benchmark-checklist/SKILL.md) | vet a measured number before reporting it |

Operate and improve:

| Skill | Use it when |
|---|---|
| [`show-me-your-work`](skills/show-me-your-work/SKILL.md) | keep a reviewable decision trail |
| [`automate-me`](skills/automate-me/SKILL.md) | turn your working habits into a personal mode skill |
| [`reflect`](skills/reflect/SKILL.md) | capture a finished task's lessons as skill edits |
| [`correct`](skills/correct/SKILL.md) | stop agents repeating the same mistakes |

Principles: 24 one-rule skills under `skills/principle-*`, indexed inline in `kid-mode` and addressable by name (for example "apply prove it works").

Playbooks: 22 step lists under [`skills/kid-mode/playbooks/`](skills/kid-mode/playbooks/), selected by `kid-mode`.

## Data handling

kstack has no server and no telemetry. Everything its skills read stays with your model provider and local tools. Scripts run locally, and PR operations use whatever CLI your platform provides (for example GitHub CLI when you use GitHub).

## License

MIT. See [LICENSE](LICENSE). Derived from pstack (MIT) by Lauren Tan.
