#!/usr/bin/env python3
"""Render fastfetch/ascii.txt from the mascot PNG.

Authoring-only helper — it needs Pillow (`python-pillow`), which is *not* a
Reckoner runtime dependency. The checked-in ASCII file is what fastfetch reads.

    scripts/render-fetch-mascot.py            # 80 cols -> fastfetch/ascii.txt
    scripts/render-fetch-mascot.py --width 64 --out fastfetch/ascii-fallback.txt

Pipeline: crop to the green disc, build a dilated ink mask, box-downsample it
to a width x width grid and keep a cell as ink when more than INK_COVERAGE of
its pixels are ink. Output is flat two-colour (disc green / ink) with hard
edges — averaging the photo instead makes the small logo look blurred. The
circle mask trims the corners to transparent, then each line pairs two grid
rows into a U+2580 block with truecolour fg (top cell) and bg (bottom cell).
At the default 40 columns the logo is 20 rows tall, matching fastfetch's Arch
logo (39x19).
"""
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

REPO = Path(__file__).resolve().parent.parent
SRC = Path.home() / "Downloads" / "image.png"
CROP = (181, 99, 703, 621)  # circle bbox in the source image
DISC = (99, 145, 99)        # sampled from the circle
INK = (26, 26, 26)          # sampled from the strokes
INK_THRESHOLD = 95          # 0-255 luminance below which a source pixel is ink
INK_DILATE = 3              # px; keeps strokes readable after downscaling
INK_COVERAGE = 0.20         # cell is ink when this fraction of it is ink
RESET = "\x1b[0m"


def cells(cols: int, src: Path):
    img = Image.open(src).convert("RGB").crop(CROP)
    ink = img.convert("L").point(lambda v: 255 if v < INK_THRESHOLD else 0)
    ink = ink.filter(ImageFilter.MaxFilter(INK_DILATE))

    rows = cols  # pixel rows; two per character row
    coverage = ink.resize((cols, rows), Image.BOX).load()

    mask = Image.new("L", (cols * 8, rows * 8), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, cols * 8 - 1, rows * 8 - 1), fill=255)
    mask = mask.resize((cols, rows), Image.LANCZOS)

    mk = mask.load()
    lines = []
    for y in range(0, rows, 2):
        runs: list[list] = []  # [fg, bg, chars]
        for x in range(cols):
            inside_top = mk[x, y] >= 128
            inside_bot = mk[x, y + 1] >= 128
            ink_top = coverage[x, y] / 255 > INK_COVERAGE
            ink_bot = coverage[x, y + 1] / 255 > INK_COVERAGE
            fg = (INK if ink_top else DISC) if inside_top else None
            bg = (INK if ink_bot else DISC) if inside_bot else None
            if fg is None and bg is None:
                ch = " "
            elif fg is not None:
                ch = "▀"
            else:
                fg, bg, ch = bg, None, "▄"
            if runs and runs[-1][0] == fg and runs[-1][1] == bg:
                runs[-1][2].append(ch)
            else:
                runs.append([fg, bg, [ch]])

        line = ""
        for fg, bg, chars in runs:
            sgr = ""
            if fg:
                sgr += f"\x1b[38;2;{fg[0]};{fg[1]};{fg[2]}m"
            if bg:
                sgr += f"\x1b[48;2;{bg[0]};{bg[1]};{bg[2]}m"
            line += sgr + "".join(chars) + (RESET if sgr else "")
        lines.append(line)

    while lines and not lines[0].strip():
        lines.pop(0)
    while lines and not lines[-1].strip():
        lines.pop()
    return lines


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--width", type=int, default=40)
    ap.add_argument("--src", type=Path, default=SRC)
    ap.add_argument("--out", type=Path, default=REPO / "fastfetch/ascii.txt")
    args = ap.parse_args()

    lines = cells(args.width, args.src)
    args.out.write_text("\n".join(lines) + "\n")
    print(f"{args.out}: {len(lines)} rows x {args.width} cols")


if __name__ == "__main__":
    main()
