# Reckoner progress ledger

Every checked box needs a command and a result. `UNVERIFIED` is a valid state; an
unproven claim is not.

## Infra

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| I1 | `.agents/` skills, agents, commands created | done | `scripts/agents-check.sh` | 2026-11-28 |
| I2 | `.opencode` shims linked | done | `readlink .opencode/agents` | 2026-11-28 |
| I3 | AGENTS.md contract + routing | done | `wc -l AGENTS.md` | 2026-11-28 |
| I4 | Docs moved into `docs/` | done | `ls docs/` | 2026-11-28 |
| I5 | Backlog reconciled | done | see `docs/DECISIONS.md` D1 | 2026-11-28 |
| I6 | Skill discovery proven in a live session | done | `opencode run --agent build` loaded `qml-panel`; listed all 8 IDs | 2026-11-28 |

## Phase 0 — audit

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P0.1 | Repo inventory | partial | `docs/AUDIT.md` | 2026-11-28 |
| P0.2 | Dependency list with package verification | partial | `docs/AUDIT.md` | 2026-11-28 |
| P0.3 | Machine assumptions (paths, users, monitors) | UNVERIFIED | — | — |
| P0.4 | External downloads / network requirements | UNVERIFIED | — | — |
| P0.5 | Licences and attribution | partial | `docs/DECISIONS.md` D5 | 2026-11-28 |

## Phase 1 — reproducible installer

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P1.1 | Single package manifest (`packages/runtime.packages`) | done | `install.sh` reads it | 2026-11-28 |
| P1.2 | `qt6-multimedia` gap fixed | done | manifest + `pacman -Q` | 2026-11-28 |
| P1.3 | `fish` runtime dependency declared | done | manifest | 2026-11-28 |
| P1.4 | Starship activated for fish | OPEN | — | — |
| P1.5 | `install.sh` idempotent / runs twice | UNVERIFIED | needs dry-run twice | — |
| P1.6 | User creation, password, sudo, ly (distro installer) | OPEN | — | — |

## Phase 2 — archiso profile

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P2.1 | Host tooling installed (archiso, qemu-full, edk2-ovmf) | OPEN | `pacman -Q` | — |
| P2.2 | Profile created from releng | OPEN | — | — |
| P2.3 | `packages.x86_64` | OPEN | — | — |
| P2.4 | airootfs payload | OPEN | — | — |
| P2.5 | efiboot entries | OPEN | — | — |
| P2.6 | Build succeeds | OPEN | `mkarchiso` log | — |

## Phase 3 — installer / ISO integration

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P3.1 | Installer phases | OPEN | — | — |
| P3.2 | Disk confirmation gate | OPEN | — | — |
| P3.3 | Logging + failure reporting | OPEN | — | — |
| P3.4 | Does not target live medium | OPEN | — | — |

## Phase 4 — desktop packaging

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P4.1 | Quickshell QML + assets included | OPEN | — | — |
| P4.2 | Hyprland Lua config included | OPEN | — | — |
| P4.3 | Fonts render | OPEN | — | — |
| P4.4 | No duplicate shell instances | OPEN | — | — |
| P4.5 | fish + starship work at login | OPEN | — | — |

## Phase 5 — applications

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P5.1 | Declare default vs optional apps | OPEN | — | — |
| P5.2 | Obsidian / Zen availability checked | OPEN | — | — |
| P5.3 | No third-party repos | OPEN | — | — |
| P5.4 | Optional apps are not hard deps | OPEN | — | — |

## Phase 6 — build and test

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P6.1 | Clean build | OPEN | — | — |
| P6.2 | UEFI VM boot | OPEN | — | — |
| P6.3 | Install to blank virtual disk | OPEN | — | — |
| P6.4 | Reboot -> systemd-boot | OPEN | — | — |
| P6.5 | ly -> Hyprland -> Quickshell | OPEN | — | — |
| P6.6 | Second clean install | OPEN | — | — |

## Phase 7 — release

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P7.1 | Name + version | OPEN | — | — |
| P7.2 | README + install docs | OPEN | — | — |
| P7.3 | Checksums | OPEN | — | — |
| P7.4 | Known issues | OPEN | — | — |
| P7.5 | NOTICE / attribution | OPEN | — | — |
