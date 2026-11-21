# AGENTS.md — working on this repo

Personal portfolio for **Dharanish A**: backend engineering work, technical
interests, and a cinematic photography gallery. Single page, no routes.

Read `README.md` too — it covers the stack, design tokens and how to add
content. This file covers what an agent needs to _not break_, plus what is
still outstanding.

---

## Current state

Working and committed. Builds clean, 10 acceptance tests pass, five linters
pass, and every section has been visually verified in headless Chrome at
390 / 768 / 834 / 1024 / 1280 / 1440 / 1920 px with no overflow.

**It is not launch-ready**, but only because content is missing — see
_What's left_ below. The code is done.

### Branches

| Branch           | What                                                                                                     |
| ---------------- | -------------------------------------------------------------------------------------------------------- |
| `master`         | The live Ember 7 implementation. Work here.                                                              |
| `nextjs-version` | A complete earlier Next.js 16 build of the same site, kept as a fallback. Do not merge it into `master`. |

Ember was chosen deliberately after considering Next.js and Astro, because
Dharanish intends to keep extending the site. **Do not propose migrating
frameworks.** If you hit an Ember limitation, solve it in Ember and say what
the constraint cost.

---

## Run and verify

```bash
npm install
npm start          # http://localhost:4200
npm run build      # -> dist/
npm test           # 10 acceptance tests, real headless Chrome
npm run lint       # css + prettier + templates + eslint + glint
npm run lint:fix   # fixes most of it
```

Run `npm run lint` and `npm test` before you call anything done. Glint
(`lint:types`) type-checks inside templates, so a bad component argument is a
compile error, not a runtime surprise.

---

## Stack and layout

Ember 7 Octane, strict-mode `.gts` templates, Vite 8 + Embroider, TypeScript,
Tailwind v4, Glint. No Ember Data — all content is static imports.

```
app/
  templates/application.gts   page composition (there is only one route)
  components/
    nav-bar.gts               sticky nav, active-section tracking, mobile menu
    section-shell.gts         shared section frame: margin index + heading
    frame-image.gts           photo OR generated "empty" placeholder
    case-study.gts            expand/collapse disclosure
    status-badge.gts          project status dot
    icons.gts                 7 inlined Lucide paths, no icon dependency
    sections/                 hero, about, engineering, projects, creative,
                              currently-exploring, contact
  modifiers/
    reveal.ts                 IntersectionObserver -> adds .is-visible
    on-insert.ts              stands in for useEffect(fn, [])
  data/                       ALL copy lives here. Never hard-code text.
  styles/tailwind.css         the entire design system
tests/acceptance/portfolio-test.ts
```

There is no React. Framer Motion, shadcn/ui and Lucide React were all replaced
(CSS keyframes + a modifier, native `<dialog>`, inlined SVG paths).

---

## Five traps that will bite you

These are all real bugs that were shipped and then fixed. They are easy to
reintroduce and none of them fail a lint or a unit test.

**1. Tailwind is NOT in `app/styles/app.css`.**
Embroider serves that file as a virtual module Vite never processes, so
Tailwind directives there are emitted as literal text and silently do nothing.
The real stylesheet is `app/styles/tailwind.css`, linked directly from
`index.html` **and** `tests/index.html`. Add a new HTML entry point and you
must link it there too. The test `the design system actually applied` asserts
computed colours and font stacks, so this fails loudly if broken.

**2. Tailwind cannot auto-detect `.gts`/`.gjs`.**
`tailwind.css` declares `@source` globs explicitly. Put components outside
`app/` and their classes get stripped from the build with no warning.

**3. `ch` and `em` resolve against the element's OWN font-size.**
The hero headline was clipped to 187px because `max-w-[18ch]` sat on an `<h1>`
whose font-size was the inherited 16px, while the display size was on the
child spans. If you set a `ch` width, set the font-size on the same element.

**4. A flex `<ul>` that is a direct grid child stretches.**
The Engineering lists sat 74px apart against a 16px `gap-y`, because the grid
row height came from the taller left column and `align-content` spread the
wrapped lines to fill. They carry `content-start` for this reason — keep it.

**5. IntersectionObserver thresholds fail on tall sections.**
A section taller than roughly three viewports never reaches a `0.05` ratio, so
Projects and Visuals never highlighted in the nav. `nav-bar.gts` now uses a
positional check against a line 30% down the viewport. Do not "simplify" it
back to an observer with a ratio threshold.

### Verifying visually

Tests and lint cannot see layout. Chrome over the DevTools Protocol can:

```js
// Emulation.setDeviceMetricsOverride, NOT --window-size.
// Chrome on Windows clamps --window-size to ~500px and will silently
// render your 390px mobile check at 504px.
```

Drive `chrome.exe --headless --remote-debugging-port=...`, set exact device
metrics, then `Page.captureScreenshot`. Check for overflow by comparing
`document.documentElement.scrollWidth` to `clientWidth` and walking for
elements whose `right` exceeds the viewport.

---

## Content rules — not negotiable

Dharanish set these explicitly. They matter more than polish because the site
represents a real early-career engineer to recruiters.

- **Never invent a GitHub URL.** `repo: ''` means the link is omitted. An
  acceptance test asserts the number of rendered GitHub links equals the
  number of projects with a non-empty `repo`.
- **Never present placeholder imagery as his photography.** Every gallery
  frame currently renders a placeholder that announces itself as empty, and
  the section says in plain text that it is a shot list, not a portfolio. A
  test enforces the `aria-label` prefix.
- **No fabricated statistics, testimonials, achievements or experience.**
- **Distinguish what he has built with from what he is learning.** The
  Engineering section does this with an underline, explained once by a legend.
  Do not flatten it into one undifferentiated skills wall.
- **No generic portfolio patterns**: no rounded-card grids, no neon, no
  gradient decoration, no scattered tech-logo icons, no sections that all look
  the same. The design is deliberately editorial and restrained.

---

## What's left to do

### A. Content — this is what blocks launch

Everything here is a data edit; no component changes needed.

1. **Photographs.** `app/data/gallery.ts` — 12 frames all have `src: ''`. Drop
   files in `public/visuals/`, set `src` and write real `alt` text. Resize and
   compress first: there is no image pipeline, images are plain `<img>` with
   `loading="lazy"`.
2. **Portrait.** `portraitFrame` at the bottom of `gallery.ts`, used by the
   About section.
3. **Repository URLs.** `app/data/projects.ts` — all six have `repo: ''`.
4. **Project stills.** Same file, all six have `image: ''`. Only the featured
   project (GalleryShip) shows one prominently.
5. **Email.** `cp .env.example .env.local`, set `VITE_CONTACT_EMAIL`. The
   Contact section hides the email row entirely until this is set. Vite
   inlines it at build time, so rebuild after changing it.

### B. Technical — before going live

6. **No prerendering.** `dist/index.html` is an empty shell; all content is
   client-rendered. Crawlers that run JS will index it, others will not, and
   social previews fall back to hand-maintained `<meta>` tags. Add
   [prember](https://github.com/ef4/prember) for static prerendering, or
   FastBoot for SSR. Neither is wired up. This is the single biggest gap.
7. **Fonts load from Google Fonts CDN.** Self-host the four families to remove
   the third-party request and the flash of fallback text.
8. **No favicon and no OG image.** `index.html` has neither. A link preview
   will currently show no image.
9. **Deployment is unconfigured.** It is a static SPA — any static host works,
   but it needs a catch-all rewrite to `index.html`.
10. **Accessibility: two palette tokens fail WCAG AA.** Measured against the
    `#0a0a0a` background:

    | Token    | Ratio      | Verdict                  |
    | -------- | ---------- | ------------------------ |
    | `bone`   | 17.38:1    | passes                   |
    | `ash`    | 6.36:1     | passes                   |
    | `signal` | 6.35:1     | passes                   |
    | `smoke`  | **3.66:1** | fails AA for normal text |
    | `steel`  | **1.82:1** | fails everything         |

    `smoke` is the default colour of the `.meta` class, so it covers every
    margin label, stack list, and the group notes — and the _inactive gallery
    filter buttons_, which are interactive controls. `steel` is used for the
    project plate numbers. Lightening `smoke` to roughly `#8a8a8a` and `steel`
    to about `#6a6a6a` would clear AA; it will slightly flatten the intended
    tonal hierarchy, so check it visually after.

### C. Unverified — I could not check these

11. About / Exploring / Contact have not been looked at below 768px.
12. Hover and focus-visible states have not been visually checked anywhere.
13. `prefers-reduced-motion` has not been visually confirmed.
14. No real-device testing. Watch iOS Safari specifically for `100dvh` in the
    hero and for native `<dialog>` behaviour in the lightbox.
15. There is no regression test for nav active-section tracking — Ember's test
    container is a scaled 640px box, so scroll-position logic cannot be
    exercised meaningfully there.

### D. Nice to have

16. 375 kB JS (116 kB gzip). An empty Ember app is already ~311 kB of that, so
    there is little to win without changing framework — which is not on the
    table.
17. `npm audit` reports ~23 advisories, all in Ember's build-time transitive
    tree (old `glob`, `rimraf`). None ship to the browser.
18. In the lightbox, placeholders use `fill` so they do not preserve their
    frame aspect ratio. Harmless now; real images use `object-contain` and
    will letterbox correctly.
