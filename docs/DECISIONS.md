# Decisions

Append-only. One entry per deviation, conflict, substitution, or unverified claim.

## D1 — `improvements.txt` backlog is already implemented

Date: 2026-11-28
Status: verified

Commit `58fb236` ("emoji picker QML panel, keyboard nav, calendar sidebar, fav
reorder") implemented the backlog. Current evidence:

- System menu arrows/Enter: `quickshell/SystemMenu.qml:105-109`
- Calendar progress, arrows, today outline: `quickshell/Calendar.qml:25-35,149,258-259`
- Emoji left/right + `Ctrl+Shift+Up/Down`: `quickshell/EmojiPicker.qml:252-279`
- Launcher favourites reorder: `quickshell/Launcher.qml:250-270`
- Close animation disabled: `hypr/hyprland.lua:84-86`

Consequence: do not rebuild these. Only the calendar keybind comment and the emoji
wheel behaviour remain.

## D2 — Calendar keeps `mod+M`

Date: 2026-11-28
Status: decided

`improvements.txt` asked for `mod+C`, but `mod+C` is clipboard
(`hypr/hyprland.lua:135`) and calendar is already `mod+M` (`:137`). Keep `mod+M`,
fix the stale `mod+C` comment in `Calendar.qml`, and do not steal an existing bind.

## D3 — `neofetch` replaced by `fastfetch`

Date: 2026-11-28
Status: decided, verified

`pacman -Si neofetch` returns missing; it is not in the official repos.
`fastfetch` is available in `extra` and satisfies the intent. `hyfetch` exists if
the cow is required. This is a substitution, not a silent removal.

## D4 — Two package manifests

Date: 2026-11-28
Status: decided

`packages/runtime.packages` is shared by `install.sh` and the ISO.
`packages/system.packages` is distro-only. `ly` must not be installed by the
dotfiles installer on an existing machine.

## D5 — Omarchy adapted, pinned

Date: 2026-11-28
Status: decided

Porting follows `.agents/skills/omarchy-port/references/omarchy-pin.md`
(`ff28eab82eaa655a11a03203c8e0fe5bc01e7de1`, MIT © David Heinemeier Hansson).
Every adapted file goes in `NOTICE`. The root Omarchy `install.sh` at this pin
references directories that do not exist in the tree; the tree is authoritative.

## D6 — Agent infra is gitignored

Date: 2026-11-28
Status: decided

`.agents/`, `.opencode/`, and `scripts/agents-link.sh` are local-only. The
recoverable map is committed at `docs/AGENT-INFRA.md`. Rebuild with
`scripts/agents-link.sh` if the links are lost; the skills themselves must be
restored from a backup if deleted.

## D7 — `ly` deferred to the distro installer

Date: 2026-11-28
Status: decided

`install.sh` provisions the shell on an existing Arch machine; creating users and
enabling a display manager is the distro installer's job (Phase 3). The runtime
manifest does not include `ly`.

## D8 — v0 scope frozen

Date: 2026-11-28
Status: decided

UEFI only, single disk, ext4, systemd-boot, one user, NetworkManager, `ly`, fish,
starship, Hyprland, Quickshell. No BIOS, LUKS, LVM, btrfs, RAID, offline install,
other compositors, or plymouth splash.
