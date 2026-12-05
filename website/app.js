/* Reckoner site. Matrix, gallery, copy, navigation. No dependencies. */
(() => {
  "use strict";

  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* CMatrix-inspired rain. Decorative, capped at 12 fps. */
  const matrix = $("#matrix-rain");
  const context = matrix?.getContext("2d", { alpha: true });
  if (matrix && context) {
    const glyphs = "01[]{}<>/\\|+-=_:;.#$@";
    let cell = 20;
    let fontSize = 14;
    let width = 0;
    let height = 0;
    let drops = [];
    let lastFrame = 0;
    let resizeFrame = 0;

    const glyph = () => glyphs[Math.floor(Math.random() * glyphs.length)];
    const resetDrop = (initial = false) => ({
      head: initial ? Math.random() * ((height / cell) + 24) : -Math.random() * 48,
      length: 5 + Math.floor(Math.random() * 12),
      speed: .65 + Math.random() * .55
    });

    const paint = (advance) => {
      context.clearRect(0, 0, width, height);
      context.font = `${fontSize}px "JetBrains Mono", monospace`;
      context.textBaseline = "top";

      drops.forEach((drop, column) => {
        for (let trail = 0; trail < drop.length; trail++) {
          const y = (drop.head - trail) * cell;
          if (y < -cell || y > height) continue;
          const fade = 1 - trail / drop.length;
          context.fillStyle = trail === 0
            ? "rgba(235, 219, 178, .9)"
            : `rgba(169, 182, 101, ${(fade * .65).toFixed(3)})`;
          context.fillText(glyph(), column * cell + (column % 3) * 2, y);
        }
        if (!advance) return;
        drop.head += drop.speed;
        if ((drop.head - drop.length) * cell > height + cell) Object.assign(drop, resetDrop());
      });
    };

    const resize = () => {
      const ratio = Math.min(window.devicePixelRatio || 1, 1.5);
      width = window.innerWidth;
      height = window.innerHeight;
      cell = width < 600 ? 22 : 20;
      fontSize = width < 600 ? 12 : 14;
      matrix.width = Math.floor(width * ratio);
      matrix.height = Math.floor(height * ratio);
      context.setTransform(ratio, 0, 0, ratio, 0, 0);
      drops = Array.from({ length: Math.ceil(width / cell) }, () => resetDrop(true));
      paint(false);
    };

    const animate = (time) => {
      window.requestAnimationFrame(animate);
      if (document.hidden || time - lastFrame < 83) return;
      lastFrame = time;
      paint(true);
    };

    resize();
    if (!reduceMotion) window.requestAnimationFrame(animate);
    window.addEventListener("resize", () => {
      window.cancelAnimationFrame(resizeFrame);
      resizeFrame = window.requestAnimationFrame(resize);
    }, { passive: true });
    if (document.fonts?.ready) document.fonts.ready.then(resize);
  }

  /* Short, occasional heading glitches. */
  const glitchTargets = $$(".glitch-text");
  glitchTargets.forEach((target) => { target.dataset.text = target.textContent.trim(); });
  if (!reduceMotion && glitchTargets.length) {
    window.setInterval(() => {
      if (document.hidden) return;
      const visible = glitchTargets.filter((target) => {
        const rect = target.getBoundingClientRect();
        return rect.bottom > 0 && rect.top < window.innerHeight;
      });
      if (!visible.length) return;
      const target = visible[Math.floor(Math.random() * visible.length)];
      target.classList.remove("is-glitching");
      void target.offsetWidth;
      target.classList.add("is-glitching");
      window.setTimeout(() => target.classList.remove("is-glitching"), 320);
    }, 5200);
  }

  /* Screenshot gallery */
  const tabs = $$(".tab");
  const image = $("#screen-image");
  const link = $("#screen-link");
  const open = $("#screen-open");
  const name = $("#screen-name");
  const desc = $("#screen-desc");
  const file = $("#screen-file");
  const indexLabel = $("#screen-index");
  const panel = $("#screen-panel");
  const viewer = $(".viewer");
  let galleryRequest = 0;

  const selectTab = (tab, focus = false) => {
    const selectedIndex = tabs.indexOf(tab);
    if (selectedIndex < 0) return;

    tabs.forEach((item) => {
      const active = item === tab;
      item.setAttribute("aria-selected", String(active));
      item.tabIndex = active ? 0 : -1;
    });

    const request = ++galleryRequest;
    const preload = new Image();
    let settled = false;

    viewer.classList.add("is-switching");
    panel.setAttribute("aria-busy", "true");

    const swap = () => {
      if (settled) return;
      settled = true;
      if (request !== galleryRequest) return;

      image.src = tab.dataset.src;
      image.alt = tab.dataset.alt;
      link.href = tab.dataset.src;
      link.setAttribute("aria-label", `Open the ${tab.dataset.name} screenshot full size`);
      open.href = tab.dataset.src;
      name.textContent = tab.dataset.name;
      desc.textContent = tab.dataset.desc;
      file.textContent = tab.dataset.file;
      indexLabel.textContent = String(selectedIndex + 1).padStart(2, "0");
      panel.setAttribute("aria-labelledby", tab.id);
      panel.setAttribute("aria-busy", "false");
      viewer.classList.remove("is-switching");
    };

    preload.addEventListener("load", swap, { once: true });
    preload.addEventListener("error", swap, { once: true });
    preload.src = tab.dataset.src;
    if (preload.complete) swap();

    if (focus) tab.focus({ preventScroll: true });
    if (window.innerWidth <= 900) {
      tab.scrollIntoView({
        behavior: reduceMotion ? "auto" : "smooth",
        block: "nearest",
        inline: "center"
      });
    }
  };

  tabs.forEach((tab) => {
    tab.addEventListener("click", () => selectTab(tab));
    tab.addEventListener("keydown", (event) => {
      const index = tabs.indexOf(tab);
      let next = index;

      if (event.key === "ArrowDown" || event.key === "ArrowRight") next = (index + 1) % tabs.length;
      else if (event.key === "ArrowUp" || event.key === "ArrowLeft") next = (index - 1 + tabs.length) % tabs.length;
      else if (event.key === "Home") next = 0;
      else if (event.key === "End") next = tabs.length - 1;
      else return;

      event.preventDefault();
      selectTab(tabs[next], true);
    });
  });

  /* Warm screenshot cache without blocking the first view. */
  const warm = () => {
    const sources = [...new Set(tabs.map((tab) => tab.dataset.src))];
    sources.forEach((src) => {
      const cached = new Image();
      cached.src = src;
    });
  };
  if ("requestIdleCallback" in window) window.requestIdleCallback(warm, { timeout: 2500 });
  else window.setTimeout(warm, 900);

  /* Install command copy */
  const copyText = async (text) => {
    try {
      await navigator.clipboard.writeText(text);
      return true;
    } catch {
      const area = document.createElement("textarea");
      area.value = text;
      area.setAttribute("readonly", "");
      area.style.position = "fixed";
      area.style.opacity = "0";
      document.body.appendChild(area);
      area.select();
      let ok = false;
      try { ok = document.execCommand("copy"); } catch { ok = false; }
      area.remove();
      return ok;
    }
  };

  $$(".copy").forEach((button) => {
    let resetTimer;
    button.addEventListener("click", async () => {
      window.clearTimeout(resetTimer);
      const ok = await copyText(button.dataset.copy || "");
      button.textContent = ok ? "copied" : "select";
      button.classList.toggle("is-copied", ok);
      button.setAttribute("aria-label", ok ? "Install commands copied" : "Select install commands");

      resetTimer = window.setTimeout(() => {
        button.textContent = "copy";
        button.classList.remove("is-copied");
        button.setAttribute("aria-label", "Copy install commands");
      }, 1600);

      if (ok) return;
      const pre = button.closest(".code")?.querySelector("pre");
      if (!pre) return;
      const range = document.createRange();
      range.selectNodeContents(pre);
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
    });
  });

  /* Reveal content once. */
  const reveals = $$("[data-reveal]");
  if (!reduceMotion && "IntersectionObserver" in window) {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-visible");
        observer.unobserve(entry.target);
      });
    }, { threshold: 0.06, rootMargin: "0px 0px -5% 0px" });
    reveals.forEach((element) => observer.observe(element));
  } else {
    reveals.forEach((element) => element.classList.add("is-visible"));
  }

  /* Scroll progress and current section. */
  const progress = $(".scroll-progress");
  const navLinks = $$(".nav a[href^='#']");
  const navSections = navLinks.map((navLink) => ({
    link: navLink,
    section: $(navLink.getAttribute("href"))
  })).filter((item) => item.section);
  let scrollTicking = false;

  const updateScroll = () => {
    const scrollable = document.documentElement.scrollHeight - window.innerHeight;
    const fraction = scrollable > 0 ? Math.min(window.scrollY / scrollable, 1) : 0;
    progress.style.transform = `scaleX(${fraction})`;

    let current = "";
    navSections.forEach(({ section }) => {
      if (section.getBoundingClientRect().top <= window.innerHeight * .35) current = section.id;
    });
    navSections.forEach(({ link: navLink, section }) => {
      const active = section.id === current;
      navLink.classList.toggle("is-active", active);
      if (active) navLink.setAttribute("aria-current", "location");
      else navLink.removeAttribute("aria-current");
    });
    scrollTicking = false;
  };

  const requestScrollUpdate = () => {
    if (scrollTicking) return;
    scrollTicking = true;
    window.requestAnimationFrame(updateScroll);
  };
  window.addEventListener("scroll", requestScrollUpdate, { passive: true });
  window.addEventListener("resize", requestScrollUpdate, { passive: true });
  updateScroll();

  /* Fine-pointer cursor: square reticle, ASCII trail, and action label. */
  if (!reduceMotion && window.matchMedia("(pointer: fine)").matches) {
    const system = document.createElement("div");
    system.className = "cursor-system";
    system.setAttribute("aria-hidden", "true");

    const trailGlyphs = ["+", "01", "/", "\\", "*"];
    const trails = trailGlyphs.map((char, index) => {
      const span = document.createElement("span");
      span.className = "cursor-trail";
      span.textContent = char;
      span.style.setProperty("--trail-alpha", String(.3 - index * .045));
      system.appendChild(span);
      return span;
    });
    const frame = document.createElement("span");
    frame.className = "cursor-frame";
    const core = document.createElement("span");
    core.className = "cursor-core";
    const label = document.createElement("span");
    label.className = "cursor-label";
    system.append(frame, core, label);
    document.body.appendChild(system);
    document.documentElement.classList.add("cursor-enabled");

    const mouse = { x: 0, y: 0 };
    const framePoint = { x: 0, y: 0 };
    const trailPoints = trails.map(() => ({ x: 0, y: 0 }));
    let started = false;
    let movingTimer;

    const place = (element, x, y, center = true) => {
      element.style.transform = `translate3d(${x}px, ${y}px, 0)${center ? " translate(-50%, -50%)" : ""}`;
    };

    const render = () => {
      framePoint.x += (mouse.x - framePoint.x) * .2;
      framePoint.y += (mouse.y - framePoint.y) * .2;
      place(core, mouse.x, mouse.y);
      place(frame, framePoint.x, framePoint.y);

      const labelX = Math.max(8, Math.min(mouse.x + 24, window.innerWidth - 62));
      const labelY = Math.max(8, Math.min(mouse.y + 22, window.innerHeight - 30));
      place(label, labelX, labelY, false);

      let leader = framePoint;
      trailPoints.forEach((point, index) => {
        point.x += (leader.x - point.x) * .18;
        point.y += (leader.y - point.y) * .18;
        place(trails[index], point.x, point.y);
        leader = point;
      });
      window.requestAnimationFrame(render);
    };

    const actionFor = (target) => {
      if (target.dataset.cursor) return target.dataset.cursor;
      if (target.matches(".viewer-link, .screenshot-shell > a")) return "OPEN";
      if (target.matches(".copy")) return "COPY";
      if (target.matches(".tab")) return "SELECT";
      return "GO";
    };

    document.addEventListener("pointermove", (event) => {
      if (event.pointerType === "touch") return;
      mouse.x = event.clientX;
      mouse.y = event.clientY;

      if (!started) {
        started = true;
        framePoint.x = mouse.x;
        framePoint.y = mouse.y;
        trailPoints.forEach((point) => {
          point.x = mouse.x;
          point.y = mouse.y;
        });
        render();
      }

      system.classList.add("is-visible", "is-moving");
      window.clearTimeout(movingTimer);
      movingTimer = window.setTimeout(() => system.classList.remove("is-moving"), 110);

      const target = event.target instanceof Element
        ? event.target.closest("[data-cursor], a, button")
        : null;
      system.classList.toggle("is-hovering", Boolean(target));
      if (target) label.textContent = actionFor(target);
    }, { passive: true });

    document.addEventListener("pointerdown", () => system.classList.add("is-pressed"), { passive: true });
    document.addEventListener("pointerup", () => system.classList.remove("is-pressed"), { passive: true });
    document.documentElement.addEventListener("mouseleave", () => {
      system.classList.remove("is-visible", "is-moving", "is-hovering", "is-pressed");
    });
    window.addEventListener("blur", () => system.classList.remove("is-visible", "is-moving"));

    $$(".btn, .copy").forEach((element) => {
      element.classList.add("magnetic");
      element.addEventListener("pointermove", (event) => {
        const rect = element.getBoundingClientRect();
        const x = Math.max(-4, Math.min(4, (event.clientX - rect.left - rect.width / 2) * .1));
        const y = Math.max(-3, Math.min(3, (event.clientY - rect.top - rect.height / 2) * .12));
        element.style.setProperty("--magnet-x", `${x.toFixed(2)}px`);
        element.style.setProperty("--magnet-y", `${y.toFixed(2)}px`);
      }, { passive: true });
      element.addEventListener("pointerleave", () => {
        element.style.setProperty("--magnet-x", "0px");
        element.style.setProperty("--magnet-y", "0px");
      });
    });
  }

  const year = $("#year");
  if (year) year.textContent = String(new Date().getFullYear());
})();
