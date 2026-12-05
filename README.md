# Reckoner

A complete desktop shell built with Quickshell, made for Hyprland.

> The only shell that truly gets out of your way.

Here is the youtube Video link: https://youtu.be/LRPfbdlwcIs?si=jAXinFnIYocbr1lF

## Included

- **Hyprland** — Lua config, Dwindle tiling, keybinds, window rules, media keys
- **Quickshell** — gruvbox bar, right-edge panels (launcher, system menu, clipboard, calendar, wifi, audio, notifications, media, wallpaper switcher), wallpaper
- **Kitty** — Gruvbox Material theme, 25% transparency, transparent TUI backgrounds
- **btop** — Gruvbox config for terminal resource monitoring
- **fastfetch** — mascot ASCII logo (custom half-block render) and system info
- **Starship** — gruvbox prompt (works in any shell; fish setup below)

## Layout

```text
hypr/       Hyprland config and helper scripts
quickshell/ Bar, right-edge panels, launcher, and theme
kitty/      Kitty config and theme
starship/   Starship prompt config
btop/       btop config
fastfetch/  fastfetch config and ASCII mascot
systemd/    cliphist clipboard-history user service
```

## Install

Arch Linux only, from the repo root:

```bash
./install.sh                 # packages + configs + cliphist service
./install.sh --dry-run       # preview every action, change nothing
./install.sh --no-packages   # skip pacman (configs only)
```

The installer installs the runtime packages (all official repos — Hyprland,
Quickshell, kitty, NetworkManager, PipeWire/WirePlumber, cliphist,
wl-clipboard, libnotify, playerctl, brightnessctl, hyprshot/grim/slurp,
noctalia, JetBrains Mono fonts), backs up any existing configs to
`~/.local/state/rice-backup/`, mirrors `hypr/ quickshell/ kitty/` via
`./sync.sh` (live-only files like `emoji-favorites.txt` are preserved), and
enables the `cliphist` user service. Then log into a Hyprland session.

## Starship (any shell)

The prompt config is synced to `~/.config/starship/starship.toml`. Activate it in
your shell init, e.g. fish (`~/.config/fish/config.fish`):

```fish
starship init fish | source
```

or zsh / bash: `eval "$(starship init zsh)"` / `eval "$(starship init bash)"`.

## Main keybinds

- `SUPER + RETURN` — Kitty
- `SUPER + SPACE` — toggle the Quickshell app launcher (`Ctrl + F` inside pins/unpins the selected app)
- `SUPER + ESCAPE` — toggle the Quickshell system menu
- `SUPER + E` — emoji picker
- `SUPER + C` — clipboard history
- `SUPER + M` — calendar, `SUPER + N` — notifications, `SUPER + W` — wifi, `SUPER + A` — audio
- `SUPER + 1..5` — switch workspace
- `SUPER + SHIFT + 1..5` — move window to workspace
- `PRINT` — toggle screenshot region selector
- `SUPER + .` — dismiss all notifications

Application launchers (browser, editor, files, music) are deliberately not
bound out of the box. Add your own in `~/.config/hypr/hyprland.lua`.

## Reckoner OS (alpha)

`making.sh` is a full-disk installer that runs from the Arch live ISO and ends
in a bootable Reckoner OS system: UEFI, systemd-boot, 2 GiB ESP + ext4 root,
one user, NetworkManager, `ly`, fish, Hyprland and Quickshell.

```bash
./making.sh --dry-run   # preview the plan, change nothing
sudo ./making.sh        # from the Arch live ISO (already root)
```

To build the live ISO:

```bash
sudo pacman -S --needed archiso qemu-full edk2-ovmf
sudo mkarchiso -v -w /var/tmp/reckoner-work -o out/ archiso/reckoner
```

The ISO autostarts the installer on tty1 (`reckoner-install` to run it again).
It is an **alpha**: test in a disposable VM, not on a disk you care about.

## Website

The landing page lives in `website/` — static HTML/CSS/JS, no build step:

```bash
python3 -m http.server -d website 8000
```

## License

MIT. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
