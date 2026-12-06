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
| P1.4 | Starship activated for fish | done (distro) | `making.sh` writes `/etc/fish/conf.d/starship.fish` and verifies it; `install.sh` on an existing machine still uses the user's own fish config | 2026-11-29 |
| P1.5 | `install.sh` idempotent / runs twice | UNVERIFIED | needs dry-run twice | — |
| P1.6 | User creation, password, sudo, ly (distro installer) | written, UNVERIFIED | `making.sh`: chroot script creates user, wheel sudoers, enables `ly.service`; `arch-chroot ... su - user -c "cd ~/reckoner && ./install.sh"` | 2026-11-29 |
| P1.7 | Shipped config has no app-specific keybinds | done | `grep -n 'zen-browser\|obsidian\|spotify\|zeditor\|nautilus\|opencode' hypr/hyprland.lua` → no binds; `./sync.sh`; `hyprctl reload`; `hyprctl configerrors` empty | 2026-11-29 |

## Phase 2 — archiso profile

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P2.1 | Host tooling installed (archiso, qemu-full, edk2-ovmf) | done | `pacman -Q archiso qemu-full edk2-ovmf` → 92-1, 11.1.3-1, 202608-1 | 2026-11-29 |
| P2.2 | Profile created from releng | done | `cp -a /usr/share/archiso/configs/releng archiso/reckoner`; UEFI-only `profiledef.sh` | 2026-11-29 |
| P2.3 | `packages.x86_64` | done | releng + `packages/system.packages` + `packages/runtime.packages`, deduplicated | 2026-11-29 |
| P2.4 | airootfs payload | done | `airootfs/usr/local/share/reckoner/` + `/usr/local/bin/reckoner-install`; tty1 autostart | 2026-11-29 |
| P2.5 | efiboot entries | done | `efiboot/loader/entries/01-archiso-linux.conf` titled Reckoner OS; systemd-boot | 2026-11-29 |
| P2.6 | Build succeeds | done | `sudo mkarchiso -v -w /var/tmp/reckoner-work -o out/ archiso/reckoner` → exit 0, `out/reckoner-0.1.0-alpha-x86_64.iso` (1.7G); xorriso listing + `unsquashfs -l` confirm kernel, initramfs, loader entries, payload | 2026-11-29 |

## Phase 3 — installer / ISO integration

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P3.1 | Installer phases | written (single file), UNVERIFIED | `bash -n making.sh` OK; `RECKONER_DISK=/dev/nvme0n1 ./making.sh --dry-run` → plan printed, no writes | 2026-11-29 |
| P3.2 | Disk confirmation gate | written, UNVERIFIED | `read -rp "Type 'yes' to erase $DISK"` in `making.sh`; dry run exits before it | 2026-11-29 |
| P3.3 | Logging + failure reporting | written, UNVERIFIED | `exec > >(tee -a /tmp/reckoner-install.log)` + `ERR` trap with line number | 2026-11-29 |
| P3.4 | Does not target live medium | written, UNVERIFIED | `live_disk()` walks `findmnt /run/archiso/bootmnt` → `lsblk PKNAME`; live disk excluded from the menu | 2026-11-29 |
| P3.5 | Static review of making.sh | done | Fixed: `su -` used fish before it was installed (now bash → `chsh` after install.sh); `/etc/sudoers.d` created; system-wide starship for fish; reserved usernames rejected; timezone path validation; zram/loop disks excluded; install log copied to `/var/log` | 2026-11-29 |

## Phase 4 — desktop packaging

| ID | Task | Status | Evidence | Date |
|---|---|---|---|---|
| P4.1 | Quickshell QML + assets included | OPEN | — | — |
| P4.2 | Hyprland Lua config included | OPEN | — | — |
| P4.3 | Fonts render | OPEN | — | — |
| P4.4 | No duplicate shell instances | OPEN | — | — |
| P4.5 | fish + starship work at login | OPEN | — | — |
| P4.6 | fastfetch mascot logo (replaces distro logo) | done | `scripts/render-fetch-mascot.py` → `fastfetch/ascii.txt` (40x20, exactly two colours `99,145,99`/`26,26,26`, hard edges; Arch logo 39x19); regen `cmp` identical; `./sync.sh`; `diff -r fastfetch ~/.config/fastfetch` clean; `fastfetch` exit 0 | 2026-12-05 |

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
| P7.1 | Name + version | done | `iso_name="reckoner"`, `iso_version="0.1.0-alpha"` in `archiso/reckoner/profiledef.sh` | 2026-11-29 |
| P7.2 | README + install docs | done | `README.md` Reckoner OS (alpha) section: making.sh, build-iso.sh, scope | 2026-11-29 |
| P7.3 | Checksums | done | `sha256sum out/reckoner-0.1.0-alpha-x86_64.iso` → `out/reckoner-0.1.0-alpha-x86_64.iso.sha256` | 2026-11-29 |
| P7.4 | Known issues | OPEN | — | — |
| P7.5 | NOTICE / attribution | OPEN | — | — |

## Website visual pass

| Task | Status | Evidence | Date |
|---|---|---|---|
| Gruvbox visual pass with shorter copy | done | Existing sections and screenshots retained; `website/index.html`, `styles.css`, `app.js` updated; no em dashes in page code | 2026-12-01 |
| Browser and interaction verification | done | `node --check website/app.js` PASS; headless Firefox: all 11 gallery tabs, ArrowDown/End/Home, copy, active nav, reveals, and local requests PASS at 320/390/768/1024/1440 px; no overflow or console errors | 2026-12-01 |
| Accessibility and fallback verification | done | axe-core WCAG 2 A/AA + 2.1 AA: 0 violations; reduced-motion: 0 hidden reveals; JavaScript disabled: 0 hidden reveals and hero image loaded | 2026-12-01 |
| Matrix layer | done | Structure unchanged; all standalone ASCII art and unused styles removed; throttled animated canvas, heading glitches, and screenshot scanlines retained; animation, hover, automatic glitch, responsive suite, and axe checks PASS | 2026-12-01 |
| Interactive cursor | done | Square reticle, five-glyph ASCII trail, action labels, press states, and magnetic buttons; pointer, timeout, magnetic, responsive, and axe checks PASS; disabled for reduced motion | 2026-12-01 |
| Production deployment | done | Wrangler 4.169.1 Pages deployment `e5af3652` on `main`; production HTML/CSS/JS SHA-256 hashes match local files; health and media return 200; production browser smoke test: 0 ASCII artifacts, matrix and cursor active, 0 console errors | 2026-12-01 |

## Desktop changes

| Task | Status | Evidence | Date |
|---|---|---|---|
| Disable all Hyprland and Quickshell shadows | done | Desktop and ISO Hyprland configs set `decoration.shadow.enabled = false`; `./sync.sh`; `hyprctl reload`; `hyprctl configerrors` empty; `hyprctl getoption decoration:shadow:enabled` → `bool: false`; Quickshell shadow/effect grep → no matches; `qs log` → no QML/JS errors | 2026-12-01 |
| Wallpaper switcher (`mod+SHIFT+W`) | done (keyboard/click injection UNVERIFIED) | New `quickshell/WallpaperSwitcher.qml` + save/restore in `Wallpaper.qml`; `hyprctl binds` → `modmask: 65` `key: W`; `qs ipc call bar wallpaper` → `hyprctl layers` shows `quickshell-wallpaper-switcher` 380x1080; panel listed `rockman.png` plus test png/jpg files with spaces and `#`; apply wrote `/home/narla/.config/quickshell/wallpapers/test blue.png` to `~/.local/state/narla-shell/wallpaper` and the blue image rendered; restart (`pkill -x quickshell; qs -d`) restored the saved path and the active border; test images removed; `./sync.sh`; `diff -r quickshell ~/.config/quickshell` → exit 0; `hyprctl configerrors` empty; post-restart `qs log` has no QML errors. Arrow/Enter/click delivery not machine-tested (no input injection; `uinput` module unavailable) | 2026-12-05 |
| Top bar transparency toggle (`mod+SHIFT+SPACE`) | done (physical keypress UNVERIFIED) | `quickshell/shell.qml` `barOpaque` + `togglebar` IPC toggles `quickshell/Bar.qml` background rectangle between opacity 0 (`pal.bg` #282828); `hypr/hyprland.lua` binds `SUPER + SHIFT + SPACE` to `qs ipc call bar togglebar`; `hyprctl binds` → `modmask: 65` `key: SPACE`; `qs ipc call bar togglebar` twice; grim bar strip (0,0 1600x30) centre pixel `srgb(58,54,51) colors=1892` → `srgb(40,40,40)` → `srgb(58,54,51) colors=1892`; `./sync.sh`; `diff -r hypr ~/.config/hypr` and `diff -r quickshell ~/.config/quickshell` show only live-only extras; `hyprctl configerrors` empty; `qs log` no QML/JS errors. Keypress delivery not injected (`uinput` unavailable) | 2026-12-05 |
| Caps lock indicator in bar | done (caps-on state change UNVERIFIED) | `quickshell/Bar.qml` shows `⇪` (U+21EA, confirmed in JetBrains Mono charset) in the right status group before flowstate, fixed 14px slot so nothing shifts; state read from the main keyboard via `hyprctl devices -j`; `hypr/hyprland.lua` binds `Caps_Lock` with `non_consuming = true` to `qs ipc call bar caps`, `quickshell/shell.qml` bumps `capsTick` on that IPC, `Bar.qml` refreshes on `capsTickChanged` (5s poll kept as fallback). `hyprctl binds -j` → `key: Caps_Lock`, `non_consuming: true`; `qs ipc call bar caps` exit 0 with no QML errors; icon render checked by temporarily forcing it visible, `grim -g "1420,0 500x30"` shows the arrow right of the clock, then reverted to `visible: bar.capsLock`; `./sync.sh`; `diff -r quickshell ~/.config/quickshell` → only live-only wallpapers; `hyprctl configerrors` empty; `qs log` no QML/JS errors. Actual Caps Lock keypress not tested (synthetic `send_shortcut` does not change lock state; no input injection tool), so the bind firing / caps still toggling is the unverified part | 2026-12-05 |
| Ship all live wallpapers, rockman default | done (ISO rebuild UNVERIFIED) | Copied 8 missing images from `~/.config/quickshell/wallpapers/` into `quickshell/wallpapers/` (flower, forest-4, grey_lain, kiddae, leaves-3, wallhaven-jerrjy, wall, White-Mountain; `sha256sum` repo vs live match, rockman `5910441e…` identical); repo now 9 files, ~25M. No QML change: `Wallpaper.qml:21` fallback already `wallpapers/rockman.png`, `WallpaperSwitcher.qml:23` lists `~/.config/quickshell/wallpapers` so fresh `install.sh`/`making.sh` via `./sync.sh` ships all 9 with rockman default. `scripts/build-iso.sh` rsyncs repo `--delete` into `airootfs/usr/local/share/reckoner/`, so ISO picks it up on next build (payload not hand-edited). `./sync.sh --dry-run` → only `.d..t...... wallpapers/`; `./sync.sh` exit 0; `diff -r quickshell ~/.config/quickshell` clean; `hyprctl reload` ok, `hyprctl configerrors` empty; `qs ipc call bar wallpaper` → `hyprctl layers` shows `quickshell-wallpaper-switcher` 380x1080; `qs log` no QML/JS errors (only existing `~/Downloads/rockman.png` fallback warning). ISO build not run (`archiso` not installed) | 2026-12-05 |
| White line at right edge with wall.jpg | done | Root cause was in the asset, not QML: `wall.jpg` (6554x4944) had a 1px white left edge and a white+black 2px right/bottom border (edge-column avg 241 vs ~60 elsewhere; all other wallpapers uniform). Cropped losslessly with `jpegtran -perfect -optimize -crop 6544x4928+8+8` (8px-aligned, no recompression; 9.9M→9.8M). Also fixed a restart race in `Wallpaper.qml` stateLoad: a saved choice now clears `usingFallback`, so the Downloads-missing error path can't stick to rockman over the saved wallpaper. `./sync.sh`, `diff -r quickshell ~/.config/quickshell` clean; single `qs -d` instance; `grim -g "1915,500 5x580"` → 100 samples min 27 max 90, 0 white pixels; `qs ipc call bar wallpaper` opens 380px panel, `close` returns it offscreen; `hyprctl configerrors` empty; `qs log` no QML/JS errors | 2026-12-05 |
| Tiny dot between time and date in top bar | done | `Bar.qml` center row rendered `"· "` before the date; removed the literal and gave `centerGroup` `spacing: 8` so time and date keep a clean gap. `./sync.sh`, `diff -r quickshell ~/.config/quickshell` clean, `qs log` no QML/JS errors | 2026-12-05 |
| Flowstate fast-forward button | done | `hypr/flowstate.sh`: new `skip` command sending SIGUSR2; renderer traps USR2, sets `SKIP_NEXT`, main loop advances one phase (unpauses, plays the phase cue, ends session cleanly if past the last break). `quickshell/FlowstatePanel.qml`: new `⏩ skip` button under pause, visible while running, calls `action("skip")`. Sandboxed run (`FOCUS_SEC=1500 BREAK_SEC=300`, isolated `XDG_STATE_HOME`, renamed copy so the live session was untouched): start `focus 1498` → skip → `break 299` → skip → `focus 1499` → skip → `break 299`; pause then skip → next phase unpaused. `./sync.sh`; `diff -r` clean except live-only kitty extras; `hyprctl configerrors` empty; `qs ipc call bar flowstate` shows `quickshell-flowstate` 380px layer, `close` hides it; `qs log` no QML/JS errors (only pre-existing wallpaper/portal/mpris warnings); live session left untouched | 2026-12-06 |
| Flowstate responsiveness (skip ate clicks, ~1s lag) | done | Root causes: `SKIP_NEXT` was a flag so rapid USR2s collapsed into one advance (lost clicks), the headless `sleep 1` delayed every skip/pause up to a full second, and skip had no optimistic UI unlike every other button. `hypr/flowstate.sh`: skip requests now counted (`SKIP_NEXT++`, consumed as N phase advances incl. clean session-complete past the last break); 1s wait sliced to 10x `sleep 0.1` breaking on skip or pause-toggle. `quickshell/FlowstatePanel.qml`: skip flips phase/doneBlocks/paused optimistically (lastPhase follows so the probe can't double-count); all three buttons dim while pressed for instant tactile feedback. Sandbox (isolated state, renamed copy): 3x USR2 in ms → 3 advances (F->B->F->B); single-skip latency 56ms; pause latency 107ms; skip past final break → `idle 0`, renderer exits. `./sync.sh`; mirror clean except live-only kitty extras; `hyprctl configerrors` empty; panel opens 380px / closes to stub; `qs log` no new errors. Live session untouched throughout | 2026-12-06 |
| Flowstate flip-flop: pause/play fought the probe (ON ITS OWN) | done | Root cause: optimistic UI had no lockout, so a periodic probe landing in the apply window overwrote the just-clicked state with a stale read (paused→playing→paused with zero extra clicks); double-clicking the toggle also pause-then-resumed. `quickshell/FlowstatePanel.qml`: confirmation lockout (`pending` + expected phase/paused, 1500ms truth fallback) so stale reads are ignored until the backend confirms; pause button debounced 600ms like primary; optimistic skip keeps phase/paused flip only (no local done-guess). `hypr/flowstate.sh`: state file is now 4-field `phase seconds run|paused done` (script reports exact completed blocks; `Bar.qml` untouched, `p[2]==="paused"` still holds); panel uses the exact count with legacy 3-field transition-counting fallback so the currently running old-code session keeps its dots. Sandbox: `focus 89 run 0` → skip → `break 60 run 1`; human-spaced rapid skips all counted; past-end skip → `idle 0 run 0`, renderer exits. `./sync.sh`; mirror clean; `hyprctl configerrors` empty; panel opens 380px/closes; `qs log` no new errors; `~/Projects/flowstate/flowstate.sh` re-mirrored (was identical to pre-change HEAD). Live session left running old in-memory code: user must stop/start once for the fast path + exact dots; until then legacy fallback applies. Same-µs synthetic double-signal can still merge (standard-signal limit, unreachable by human clicks) | 2026-12-06 |
