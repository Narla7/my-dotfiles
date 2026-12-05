# fastfetch

`config.jsonc` — module list and logo wiring. `ascii.txt` — the Reckoner mascot,
used as the fetch logo instead of the distro logo.

## The mascot

`ascii.txt` — 40x20 two-colour half-blocks rendered from `~/Downloads/image.png`
(circle bbox `522x522+181+99`). Every cell is either disc sage green or ink; a
cell is ink when >20 % of it is ink, and the circle mask leaves the corners
transparent. Hard edges on purpose — blurred rims read as a halo. The fallback
is the same render at 56x28.

Both are generated, not hand-edited:

```bash
scripts/render-fetch-mascot.py                                  # 40x20 (current)
scripts/render-fetch-mascot.py --width 56 --out fastfetch/ascii-fallback.txt
```

40 columns is deliberate: the logo is 20 rows tall, matching fastfetch's built-in
Arch logo (39x19) almost exactly, so the info block sits where it always has.

The script is authoring-only and needs Pillow; fastfetch itself reads the plain
file with `logo.type: file`, which passes the SGR escapes through verbatim. No
image backend (chafa/kitty graphics) and no runtime dependency.

## Notes

- `~/.config/fastfetch/ascii.txt` is the path referenced by the config; it is
  mirrored by `./sync.sh`.
- The GPU row is a `custom` module hard-coded to `Integrated Graphics`; delete it
  and restore `"gpu"` if you want the real card back.
