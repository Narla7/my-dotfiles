# Repository audit — Phase 0

Status: partial. Verified claims are marked with their evidence; everything else is
`UNVERIFIED`. Do not treat this as complete until every section has a source.

## 1. Inventory

| Area | Files | Role |
|---|---|---|
| Compositor | `hypr/hyprland.lua` | Lua config, keybinds, rules, autostart |
| | `hypr/flowstate.sh` | focus timer backend; writes state file |
| | `hypr/toggle-screenshot.sh` | grim/slurp wrapper |
| Shell | `quickshell/*.qml` | bar, panels, launcher, notifications, wallpaper |
| | `quickshell/{Gruvbox,Miasma}.qml` | palettes |
| | `quickshell/assets/type.wav`, `wallpapers/rockman.png`, `arch.svg` | assets |
| Terminal | `kitty/kitty.conf`, `kitty/current-theme.conf` | theme + opacity |
| Prompt | `starship/starship.toml` | gruvbox prompt |
| Monitor | `btop/btop.conf` | gruvbox btop |
| Service | `systemd/user/cliphist.service` | clipboard history |
| Install | `install.sh`, `sync.sh` | dotfiles install + mirror |
| Docs | `AGENTS.md`, `README.md`, `docs/` | instructions + plan |

Entrypoints at login: Hyprland (`hyprland.lua` autostart) ->
`systemctl --user enable --now cliphist.service` -> `quickshell`.

## 2. Runtime dependencies

Verified with `pacman -Si` on 2026-11-28; all listed packages resolve in `extra`
unless noted.

| Command | Package | Required by | Verified |
|---|---|---|---|
| `hyprctl`, `Hyprland` | `hyprland` (0.57.2) | compositor | yes |
| `quickshell`, `qs` | `quickshell` (0.3.2) | shell | yes |
| `kitty` | `kitty` | terminal, keybind | yes |
| `wpctl`, `pipewire` | `pipewire`, `pipewire-audio`, `wireplumber` | volume, media | yes |
| `nmcli` | `networkmanager` | wifi panel | yes |
| `cliphist`, `wl-copy`, `wl-paste` | `cliphist`, `wl-clipboard` | clipboard panel | yes |
| `playerctl` | `playerctl` | media keys, MPRIS | yes |
| `brightnessctl` | `brightnessctl` | brightness keys | yes |
| `hyprshot`, `grim`, `slurp` | `hyprshot`, `grim`, `slurp` | screenshots | yes |
| `notify-send` | `libnotify` | notifications | yes |
| emoji data | `noctalia` | emoji picker | yes |
| bell sounds | `sound-theme-freedesktop` | flowstate sounds | yes |
| `pw-play` | `pipewire-audio` | flowstate bells | yes |
| `rsync` | `rsync` | `sync.sh` | yes |
| `starship` | `starship` | prompt | yes |
| `btop` | `btop` | monitor | yes |
| `fish` | `fish` | default shell (distro) | yes, not installed by `install.sh` |
| `ly` | `ly` | login manager (distro) | yes, not installed by `install.sh` |
| QtMultimedia | `qt6-multimedia` | `TypingFeedback.qml`, `Launcher.qml` | yes, **was missing** |
| `fastfetch` | `fastfetch` | system info | yes |
| `neofetch` | — | requested in notes | **not in repos** |

## 3. Applications

Keybind-only, optional: `zen-browser` (`mod+Shift+Return`), `nautilus`
(`mod+Shift+F`), `obsidian` (`mod+Shift+O`), `spotify` (`mod+Shift+S`), `zeditor`
(`mod+Shift+Z`), `opencode` (`mod+Shift+C`). `install.sh:243` warns when absent.
They are not hard dependencies and must not become ones in the ISO.

## 4. Machine assumptions

| Assumption | Location | Status |
|---|---|---|
| Monitor `HDMI-A-1` 1920x1080@60 | `hypr/hyprland.lua:13` | UNVERIFIED for other hardware |
| Old Intel GPU needs `skip_non_kms_dmabuf_formats = false` | `hypr/hyprland.lua:20-22` | documented quirk |
| `$HOME/.config/hypr/*.sh` absolute invocation | `hyprland.lua:205` | path assumption |
| `~/Projects/flowstate/flowstate.sh` identical copy | `AGENTS.md` | external path |
| `~/.config/fish/config.fish` live-only | `AGENTS.md` | outside repo |
| User name `narla` in repo path only | `README.md`/true path | not in configs |

Full sweep for hardcoded users, mounts, and device names: UNVERIFIED.

## 5. External downloads / network

- Runtime: none; fonts/textures are local (this repo has no web assets).
- `install.sh` installs from pacman only; no AUR, no curl|sh.
- ISO build will require pacman mirrors and `mkarchiso`; offline install is out of
  v0 scope.
- Omarchy porting fetches from GitHub at a pinned commit; not a runtime dependency.

## 6. Services

| Unit | Installed by | Enabled by |
|---|---|---|
| `cliphist.service` (user) | `install.sh:193` | `install.sh:195-212`, also `hyprland.lua:217` |
| `ly.service` (system) | distro installer (OPEN) | distro installer (OPEN) |

## 7. Known gaps

1. `install.sh` package list lacked `qt6-multimedia` (fixed in `packages/runtime.packages`).
2. `install.sh` does not install `fish`; Starship is not activated for fish.
3. `ly`, user creation, sudo, password, systemd-boot: distro installer only, not built.
4. `neofetch` unavailable; `fastfetch` substituted (see `docs/DECISIONS.md` D3).
5. `archiso`, `qemu-full`, `edk2-ovmf` not installed on this host.
6. `Calendar.qml` header comment says `mod+C`; actual bind is `mod+M`.
7. Emoji wheel-page behaviour not verified.
8. `.agents` infra is gitignored; recovery map only in `docs/AGENT-INFRA.md`.

## 8. Licences

- Reckoner repo: MIT (`LICENSE`).
- Omarchy (adapted installer patterns): MIT © David Heinemeier Hansson. Requires the
  notice in `NOTICE`; see `docs/DECISIONS.md` D5.
- No other borrowed code identified yet: UNVERIFIED until the port begins.
