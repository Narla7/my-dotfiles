# Reckoner website

Static one-page site for Reckoner. No build step, no framework, no external
requests.

```bash
python3 -m http.server 8000
# http://localhost:8000  (run this from the site directory)
```

## What is here

```text
index.html        hero, screenshot gallery, shell notes, install
styles.css        gruvbox-dark layout, responsive frames, reduced motion
app.js            matrix rain, glitches, cursor, gallery, copy, scroll state
health            plain-text endpoint for the preview health check
assets/
  screens/        clean 1600×900 WebP screenshots of the actual session
  og.png          social preview card
  arch.svg        favicon / mark
  fonts/          JetBrains Mono woff2 (OFL, see OFL.txt)
```

The gallery is a tabbed viewer, not a recreated shell. It shows all eleven
panels from the real 1920×1080 screenshots, cleaned and downscaled:

- The OpenCode window is removed by compositing the clean desktop from the
  launcher screenshot into the left side of each panel shot.
- Wi-Fi SSIDs and the two personal URLs in the clipboard history are blurred.
- The bar clock/title are consistent across the gallery (from the clean
  launcher shot).

Content reveals once as it enters the viewport. Screenshot changes are
preloaded, and the panel index scrolls horizontally on small screens. A
throttled matrix canvas, short heading glitches, and scanlines decorate the
existing sections. Fine pointers get a square cursor, ASCII trail, action
labels, and magnetic buttons. The rain is static and
the cursor and other motion are removed under `prefers-reduced-motion`.

The shell is v1.0.0. Reckoner OS is marked "coming soon" with a contributors
link; no OS build or ISO details are published on the site yet.

Deploy the contents of this directory (in the main repo, `website/`) to any static host; `index.html` is the entry.
