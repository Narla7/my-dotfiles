# Reckoner

Personal Arch Linux dotfiles — Hyprland (Lua) + Quickshell + kitty — being packaged
into an installable Arch-based distribution. No build step, tests, lint, or CI.
Verify by syncing to `~/.config` and exercising the running Wayland session.

## Start here — mandatory

1. Before your first edit, load the skill named below and **say which one you
   loaded**. If none matches, load `reckoner`. If it fails to load, stop.
2. **Reconcile before building.** Much of `improvements.txt` already exists (commit
   `58fb236`). Read the file and `git log -S` first; report `DONE`/`OPEN` with
   file:line.
3. **No evidence, no checkbox.** Append the command and result to
   `docs/PROGRESS.md`. Record conflicts/substitutions in `docs/DECISIONS.md`.
4. Never edit `~/.config` — edit here, then `./sync.sh`.

| Task touches | Load skill |
|---|---|
| `quickshell/*.qml`, panels, inputs, IPC, keys | `qml-panel` |
| `hypr/hyprland.lua`, keybinds, animations, rules | `hypr-lua` |
| `install.sh`, packages, fish/starship/ly/user | `installer-hardening` |
| `archiso/`, `packages.x86_64`, boot entries | `archiso-build` |
| anything adapted from Omarchy | `omarchy-port` |
| ISO or install verification in QEMU | `vm-boot-test` |
| any edit in `hypr/ quickshell/ kitty/ starship/ btop/ fastfetch/` | `rice-sync-verify` before claiming done |

## Two threads

- **Desktop:** `improvements.txt`, Quickshell, Hyprland behaviour.
- **Distribution:** `docs/PLAN.md` (authoritative), `docs/PROGRESS.md`,
  `docs/AUDIT.md`, `docs/DECISIONS.md`.
- `making.sh` is the single-file full-disk installer (Arch live ISO → Reckoner
  OS). `archiso/reckoner` is the UEFI-only live ISO profile, derived from
  `releng`; `reckoner-install` autostarts on tty1. Build with
  `sudo mkarchiso -v -w /var/tmp/reckoner-work -o out/ archiso/reckoner`.

`docs/PLAN.md` is the distro contract: preserve the desktop and the existing
installer, inspect before changing, no destructive host operations, test in a VM,
and mark unverified work as unverified.

## Repo is the source of truth — always sync

- After any edit run `./sync.sh` (preview with `--dry-run`). It mirrors `hypr/`,
  `quickshell/`, `kitty/`, `starship/`, `btop/`, `fastfetch/` into
  `${XDG_CONFIG_HOME:-$HOME/.config}`.
- `sync.sh` overwrites files but never deletes live-only extras. It excludes
  `*.bak*`, `*.log`, `*.swp`, `*~`, `emoji-favorites.txt`.
- Scripts and QML invoke `~/.config/hypr/*.sh` by absolute path, so the live copy
  is what runs; changes are untestable until synced.
- `diff -r hypr ~/.config/hypr` (etc.) must show only live-only extras.
- `install.sh` installs `packages/runtime.packages`, backs up to
  `~/.local/state/rice-backup/`, runs `sync.sh`, installs the cliphist unit.
- `hypr/flowstate.sh` is byte-identical to `~/Projects/flowstate/flowstate.sh`.

## Wiring (details in `reckoner/references/architecture.md`)

- `hypr/hyprland.lua` is the only config (Hyprland 0.57.2, Lua required on 0.56+).
- Workspace count is duplicated in `hyprland.lua` and `Bar.qml`'s `[1..5]` model.
- Right-edge panels derive `SidePanelWindow`, use `Gruvbox.qml`, and set
  `namespace: "quickshell-<name>"`. Adding one means a QML file, four touchpoints
  in `shell.qml` (property, `closeAllBut`, `sidePanelOpen`, `openXxx`), an IPC
  function on `bar`, and a keybind. `Calendar.qml` follows the same plumbing.
- `shell.qml` IPC target `bar`: `wifi`, `audio`, `close`, `clipboard`, `emoji`,
  `calendar`, `launcher`, `system`, `notifications`, `mpris`, `flowstate`,
  `sysmon`, `wallpaper`; target `notifications`: `dismiss`, `dismissAll`.
- Every text input uses `TypingFeedback.qml` (transparent `TextInput` + overlay;
  `masked: true` for passwords). Requires `qt6-multimedia`.
- `flowstate.sh` writes `~/.local/state/flowstate/bar` as `phase seconds [paused]`;
  `Bar.qml` parses exactly that.
- Emoji data: `/usr/share/noctalia/assets/emoji.json`; favourites live at
  `~/.config/hypr/emoji-favorites.txt` (live-only).
- Themes: bar + right-edge panels use `Gruvbox.qml`; calendar, notifications, and
  wallpaper use `Miasma.qml`.
- Starship: `starship/starship.toml`; fish loads it from live-only
  `~/.config/fish/config.fish`.

## Verify

- `hyprctl reload` then `hyprctl configerrors` (must be empty). `hyprctl dispatch`
  takes a Lua expression; use `hyprctl eval` for probes.
- `qs log` must have no QML/JS errors (ignore Qt textinput/portal warnings).
- Panels: `qs ipc call bar <target>`, `hyprctl layers | grep quickshell-<name>`,
  `qs ipc call bar close`.
- Scripts: `bash -n`, then sync, then run the installed copy.
- Animation leaves cannot be read back on 0.57; verify by reading the file.

## QML gotchas

- Specific `Keys.on*Pressed` handlers run before a generic `Keys.onPressed` and
  accept the event; modified combos like Ctrl+Shift+Up never reach it. Use one
  `Keys.onPressed` with an explicit key + modifier switch.
- Do not reintroduce fuzzel/rofi for keyboard-driven UI; use QML panels.
- Check `hyprland.lua` for keybind conflicts first. `mod+C` is clipboard; calendar
  is `mod+M` (`Calendar.qml`'s `mod+C` comment is stale).

## Deliberate quirks — don't "fix" them

- `quirks.skip_non_kms_dmabuf_formats = false` — required on this GPU, or
  transparent surfaces render black and kitty fails with "No EGLConfigs".
- kitty `background_opacity 0.5625` with `@1.0` modifiers equalizes text/padding
  alpha; changing either reintroduces the band.
- `Bar.qml` reads volume via `wpctl`; the Qt PipeWire binding is broken in 0.3.x.

## Known gaps (verified 2026-11-28)

- `qt6-multimedia` was missing from the installer (now in the manifest); `fish` was
  missing; `ly` and user setup belong to the distro installer.
- `neofetch` is not in the repos; `fastfetch` is the substitute (`hyfetch` exists).
- `archiso`, `qemu-full`, `edk2-ovmf` are not installed on this host.
- Agent infra lives in gitignored `.agents/`; see `docs/AGENT-INFRA.md`.
