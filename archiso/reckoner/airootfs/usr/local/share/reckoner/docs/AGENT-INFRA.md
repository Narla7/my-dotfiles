# Agent infrastructure

The agent brain is local-only and gitignored. This file is the committed map so it
can be rebuilt or audited.

## Why two directories

- `.agents/skills/` is a native OpenCode discovery root for project skills.
- `.agents/agents/` and `.agents/commands/` are **not** discovered there; OpenCode
  only reads `.opencode/agents/` and `.opencode/commands/`. `scripts/agents-link.sh`
  creates relative symlinks into `.opencode/`. `--copy` is the fallback if the file
  watcher does not follow directory symlinks.

## Layout

```text
.agents/
├── skills/<id>/SKILL.md          # canonical procedures
├── skills/<id>/references/       # deep docs, loaded on demand
├── agents/<name>.md              # subagent system prompts (V2 frontmatter)
└── commands/<name>.md            # slash commands
.opencode/
├── opencode.jsonc                # permissions
├── agents -> ../.agents/agents
└── commands -> ../.agents/commands
scripts/
├── agents-link.sh                # link | --copy | --force
└── agents-check.sh               # 8-point meta-test
```

## Skills

| ID | Use when |
|---|---|
| `reckoner` | start of any task; repo map + invariants + routing |
| `rice-sync-verify` | after every edit and before claiming a change works |
| `qml-panel` | any Quickshell panel, input, key/mouse handling, IPC |
| `hypr-lua` | `hyprland.lua`, keybinds, animations, rules |
| `installer-hardening` | `install.sh`, manifests, user/fish/starship/ly |
| `archiso-build` | archiso profile, packages, boot, ISO build |
| `omarchy-port` | anything adapted from Omarchy |
| `vm-boot-test` | QEMU ISO/install verification |

## Subagents

| Agent | Mode | Can write | Purpose |
|---|---|---|---|
| `qml-reviewer` | subagent | no | severity-ordered diff review |
| `installer-auditor` | subagent | only `docs/AUDIT.md` | Phase 0 inventory |
| `iso-tester` | subagent | no | disposable QEMU tests |

## Commands

| Command | Agent | Purpose |
|---|---|---|
| `/verify` | build | read-only sync/diff/log checks |
| `/sprint` | build | next unchecked PLAN item |
| `/audit` | installer-auditor (subagent) | refresh `docs/AUDIT.md` |

## Load order

1. `AGENTS.md` (always injected): contract, routing table, invariants.
2. The routed skill: procedure + gate.
3. Skill references: only when the procedure says to.

Routing lives in `AGENTS.md`, not in a conductor skill, so the agent does not have
to call a skill correctly before it can route. If a routed skill is missing, the
contract says stop and report.

## Meta-test

```bash
cd ~/rice
bash scripts/agents-link.sh
bash scripts/agents-check.sh
```

Checks: required skills exist with frontmatter and a "Use …" description; line
budgets; routing targets; referenced files exist; `opencode.jsonc` parses; links
exist and the linker is idempotent; shell syntax. Exit 0 = infra sound.

Prove discovery in a real session:

```bash
opencode run --agent build "Use the skill tool to load qml-panel and reply with its first heading."
opencode run --agent qml-reviewer "Review the working tree and report findings."
```

If `.opencode/agents` is not followed, run `scripts/agents-link.sh --copy`.

## Permissions

`.opencode/opencode.jsonc` allows normal work and asks before `sudo`, `dd`, `mkfs*`,
`sgdisk`, `parted`, `mount`/`umount`, and `git push`, and denies reads of
`~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.config/gh`. Subagents have their own tighter
deny-by-default rules in `.agents/agents/*.md`.

## Recovering a deleted brain

The skills are prose. Rebuild by rerunning the spec in this file and restoring
`AGENTS.md` from git. If the `.agents` tree is gone, there is no copy in git — keep
a private backup if that matters.
