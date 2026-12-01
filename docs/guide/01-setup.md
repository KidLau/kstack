# Set up kstack

kstack is a folder of skills, not a plugin or a service. Setup is one copy and a short conversation.

## Install the skills

Clone the repo and copy its `skills/` directory into your harness's skills folder:

```text
git clone https://github.com/KidLau/kstack.git
cp -R kstack/skills/* <your skills folder>/
```

Common skills folders:

| Harness | User skills | Project skills |
| --- | --- | --- |
| GitHub Copilot | `~/.copilot/skills/` | `.github/skills/` |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex | `~/.agents/skills/` | `.agents/skills/` |

Copy the whole `skills/` directory so the relative links between skills keep working. To refresh after a `git pull`, copy again; overwriting is harmless. No plugin install, CLI login, model config, or external service is required.

kstack pins no model. Where your harness lets you choose a model per agent, pick by role: strong models for code, architecture, and judgment; faster models for mechanical edits; diverse models for a review panel. Where it does not, use the platform default. See the Platform notes section in [`kid-mode`](../../skills/kid-mode/SKILL.md) for how to map the few capabilities that vary by harness.

## Offer verification, or don't

When you start a task, kstack asks how you will prove the change works. If your project has no scripted way to drive the app, run [`/create-verification-skill`](../../skills/create-verification-skill/SKILL.md). It writes a project-local `verify-<app>/` skill that teaches agents to drive your app the way a user does, and proves the skill works once before handing it over. You can run it any time. [Verify and ship](./06-verify-and-ship.md#create-a-project-verification-skill) covers it in depth.

If you are new to kstack, do this. An agent that can check its own work keeps going until the check passes. An agent that cannot hands every result back to you to check by hand. Of everything in this guide, the verification skill pays off the most.

For code with concurrency, retries, a state machine, or a parser, consider [`/create-formal-verification-skill`](../../skills/create-formal-verification-skill/SKILL.md). Tests check the cases someone thought to write. A formal verification skill checks one key property, such as "a job never runs twice at once", in every case within a stated scope. [Verify and ship](./06-verify-and-ship.md#prove-a-property-with-a-formal-verification-skill) covers it.

## Keep the cost in check

kstack spends extra tokens on subagents and review panels. That is the price of the rigor. To spend fewer:

- Use faster models for mechanical roles where your harness allows it, strong models for judgment.
- Make review panels shorter. Each entry runs one subagent.
- Save `/kid-mode` for work that needs rigor. A small, obvious edit does not.

## Run your first task

Pick something real but small, and describe it the way you would describe it to a colleague:

```text
/kid-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

Watch the todo list. Its first items are the matched playbook's steps copied in, the Feature playbook for this prompt.

From here you can type normal follow-ups. To keep `/kid-mode` active for the whole chat, attach it as a persistent skill if your harness supports that, or keep it in context by naming it in your prompts. Plain one-message attachment fades as the chat moves on.

Next: [Route work through `/kid-mode`](./02-kid-mode.md).
