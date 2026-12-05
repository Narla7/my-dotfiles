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

The logo is a checked-in ASCII file (`fastfetch/ascii.txt`, `logo.type: file`),
not an image backend: no chafa/kitty-graphics dependency, and it renders the same
in a tty, kitty, and over ssh. It is a truecolour half-block render of the user's
mascot (`scripts/render-fetch-mascot.py`), so the disc keeps the source colours
and the terminal background does not show through the logo. `--logo-type file`
passes embedded SGR escapes through. The GPU module is a hard-coded `custom` row
(`Integrated Graphics`) per user request; restore `"gpu"` for real detection.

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

## D9 — The distro installer is one file: `making.sh`

Date: 2026-11-29
Status: decided

The earlier `installer/{helpers,phases}/` sketch is dropped for v0. `making.sh`
is a single interactive bash script: preflight, answers, partition, pacstrap,
chroot setup, clone, `install.sh`, systemd-boot, verify. No `archinstall`, no
Python orchestrator, no gum/jq dependency, no ISO profile yet. `install.sh`
stays the single entrypoint for dotfiles on an existing machine.

## D10 — Full-disk layout: Omarchy geometry, ext4 root

Date: 2026-11-29
Status: decided

`making.sh` uses the Omarchy full-disk geometry (1 MiB alignment, 2 GiB FAT32
ESP at `/boot`, remainder for root) but keeps D8's ext4 root. No btrfs
subvolumes, no LUKS, no swap partition, no swapfile, no zram in v0.
Bootloader is systemd-boot, not Omarchy's Limine. Sources: `omarchy-iso`
`8513a2c` (`configs/airootfs/root/configurator`), attribution in `NOTICE`.

## D11 — No optional applications, no application keybinds

Date: 2026-11-29
Status: decided

`zen-browser`, `nautilus`, `obsidian`, `spotify`, `zeditor` and `opencode` are
not installed by `making.sh` or `install.sh`; the user installs what they want.
Their `hyprland.lua` binds were removed so a fresh Reckoner install ships only
Quickshell IPC binds plus core window/workspace/media controls. `install.sh`
still warns when those apps are missing. A keybind-creator script is planned
for user-local app binds.

## D12 — `install.sh` runs in the target chroot, not the live root

Date: 2026-11-29
Status: decided

`making.sh` clones `https://github.com/Narla7/Reckoner-Shell.git` and runs
`install.sh` inside `arch-chroot` as the new user before the reboot. Running it
in the live shell would write to the ISO overlay and lose the desktop on
reboot. `install.sh` calls `sync.sh`; that is required, not optional, because
it is what installs the Quickshell/Hyprland config. On a fresh target there is
nothing to overwrite; on an existing machine `install.sh` backs up first.
`tzdata` was added to `packages/system.packages` because `base` does not pull
it in and `/etc/localtime` needs it.

## D13 — archiso profile is releng plus Reckoner, UEFI only

Date: 2026-11-29
Status: decided

`archiso/reckoner` is copied from the installed `releng` profile (archiso 92-1),
not written from memory. For the alpha it keeps the full releng package set and
appends `packages/system.packages` + `packages/runtime.packages`, so the live
environment is the familiar Arch rescue environment plus the Reckoner payload.
That makes the ISO larger than necessary; trimming is post-alpha work.
`bootmodes=('uefi.systemd-boot')` only. `reckoner-install` autostarts on tty1
and reads the payload from `/usr/local/share/reckoner` (`RECKONER_SRC`), so no
network clone is needed to start, though packages still download.
`making.sh` probes the network over HTTPS instead of ICMP because QEMU user
networking cannot ping.

## D14 — Wallpaper switcher stays in-shell; no `swww`/`hyprpaper`

Date: 2026-12-05
Status: decided

The wallpaper is a Quickshell `PanelWindow` on `WlrLayer.Background`
(`quickshell/Wallpaper.qml`), not a compositor wallpaper daemon. A switcher
built on `swww` or `hyprpaper` would add a package and a second background
surface fighting the existing one, so the switcher is a normal right-edge
panel that only changes the image source.

- Images are read from `${XDG_CONFIG_HOME:-~/.config}/quickshell/wallpapers`
  only. That is the synced copy of `quickshell/wallpapers/`; `sync.sh` never
  deletes live-only files, so personal images added there survive sync.
- The chosen absolute path is persisted at
  `${XDG_STATE_HOME:-~/.local/state}/narla-shell/wallpaper`, the same state
  root the launcher already uses. With no saved choice the old behaviour is
  kept: `~/Downloads/rockman.png`, then the bundled `wallpapers/rockman.png`.
- Keybind is `mod+SHIFT+W` (next to `mod+W` for wifi). Applying an image closes
  the panel; there is no random/shuffle action.
- Only png/jpg/jpeg are listed. WebP would need `qt6-imageformats` in the
  runtime manifest; it is installed on the dev host but not declared, so it is
  deliberately not advertised yet.
