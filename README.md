# Dharanish A — Portfolio

Personal site: backend engineering work, technical interests, and a visual
gallery for photography and cinematography.

```bash
npm install
npm start          # http://localhost:4200
npm run build      # production build into dist/
npm test           # acceptance tests in headless Chrome
npm run lint       # css, formatting, templates, js, types
npm run lint:fix   # fix what can be fixed automatically
```

## Stack

Ember 7 (Octane, strict-mode `.gts` templates) · TypeScript · Vite 8 +
Embroider · Tailwind CSS v4 · Glint for template type-checking.

No Ember Data — all content is static and imported from `app/data/`.

### Things worth knowing before you edit

**Tailwind lives in `app/styles/tailwind.css`, not `app/styles/app.css`.**
Embroider serves `app.css` as a virtual module (`/@embroider/virtual/app.css`)
that Vite's CSS pipeline never touches, so Tailwind directives placed there are
emitted as literal text and silently do nothing. The design system is therefore
a real Vite asset linked directly from `index.html`.

Two consequences:

1. **Every HTML entry point must link it.** `index.html` _and_ `tests/index.html`
   both carry `<link rel="stylesheet" href="/app/styles/tailwind.css">`. If you
   add another entry, link it there too.
2. **Tailwind cannot auto-detect `.gts`/`.gjs`**, so `tailwind.css` declares
   `@source` globs explicitly. A new directory outside `app/` needs a new
   `@source` line or its classes will be stripped from the build.

The test `the design system actually applied` in
`tests/acceptance/portfolio-test.ts` guards both of these — it asserts the
computed background colour and font stacks, so a broken CSS pipeline fails CI
rather than shipping an unstyled site.

## Design system

Dark only. Tokens live in `app/styles/tailwind.css` under `@theme`.

| Token                     | Value                             | Use                                 |
| ------------------------- | --------------------------------- | ----------------------------------- |
| `ink`                     | `#0A0A0A`                         | page background                     |
| `surface` / `raise`       | `#121212` / `#181818`             | raised areas                        |
| `bone`                    | `#F2F0EB`                         | primary text                        |
| `ash` / `smoke` / `steel` | `#929292` / `#6A6A6A` / `#3D3D3D` | descending emphasis                 |
| `signal`                  | `#648CFF`                         | accent — used sparingly, on purpose |

Two typographic registers carry the two halves of the site. Engineering
sections use **Space Grotesk** with **JetBrains Mono** for metadata; the
creative sections and the closing invitation switch to **Instrument Serif**
italic. **Inter** sets body copy. The hero states the idea directly: line one in
technical caps, line two in serif italic.

Fonts load from Google Fonts in `index.html`. Self-hosting them would remove the
third-party request and the flash of fallback text — worth doing before launch.

Shared layout classes: `.shell` (page gutter), `.margins` (narrow metadata
column plus content), `.meta` (mono marginalia). Custom utilities:
`sensor-field` (hero dot lattice), `film-grain`, `hairline-t`, `frame-dots`.

### Motion

Framer Motion is React-only, so motion is CSS driven by one small modifier:

- `app/modifiers/reveal.ts` — an IntersectionObserver that adds `.is-visible`.
  Use as `<div data-reveal {{reveal}}>` or `{{reveal delay=120}}` to stagger.
- The hero's staged entrance is CSS keyframes (`.hero-line`, `.hero-fade`) with
  arbitrary `[animation-delay:...]` utilities.
- Disclosures animate with a `grid-template-rows: 0fr → 1fr` transition, which
  reaches the content's natural height without measuring it in JS.
- `prefers-reduced-motion` collapses all of it and forces revealed content
  visible.

`app/modifiers/on-insert.ts` stands in for `useEffect(fn, [])` where a component
needs window listeners or an observer.

## Editing content

All copy and data is centralised in `app/data/` — no text is hard-coded in
components.

| File           | Contents                                                 |
| -------------- | -------------------------------------------------------- |
| `site.ts`      | name, role, headline, links, availability, section index |
| `projects.ts`  | the six projects, stacks, statuses, case studies         |
| `interests.ts` | the five interest groups                                 |
| `gallery.ts`   | the visual gallery's frames                              |
| `exploring.ts` | the "Always in progress" journal entries                 |

### Adding your photography

Every frame in `app/data/gallery.ts` currently has `src: ''`, which renders a
generated placeholder labelled as empty. Nothing in the gallery claims to be
finished work until you replace it.

1. Drop image files into `public/visuals/`.
2. Set `src` and write an `alt` string:

```ts
{
  id: 'f01',
  frame: '01',
  category: 'Cinematic Frames',
  caption: 'Night street, available light, shallow depth',
  aspect: 'wide',
  src: '/visuals/frame-01.jpg',
  alt: 'A wet street at night lit only by shopfronts',
  hue: 220,
}
```

`FrameImage` swaps the placeholder for an `<img>` automatically. `aspect` drives
the footprint in the grid — `wide`, `landscape`, `square`, `portrait`, `tall` —
so varying it is what keeps the layout asymmetrical.

There is no `next/image` equivalent here: images are plain `<img>` with
`loading="lazy"`. **Resize and compress before adding them** — nothing in the
build will do it for you.

The About section's portrait slot is `portraitFrame` at the bottom of
`app/data/gallery.ts`.

### Project images and repository links

`repo` and `image` are empty strings for every project. The source link and the
still are omitted rather than guessed — fill them in with real URLs:

```ts
repo: 'https://github.com/Dharan-07/galleryship',
image: '/projects/galleryship.jpg',
```

An acceptance test asserts that the number of rendered GitHub links equals the
number of projects with a non-empty `repo`, so a guessed URL cannot sneak in.

### Email

The Contact section hides the email row until you set it:

```bash
cp .env.example .env.local
# VITE_CONTACT_EMAIL=you@example.com
```

Vite inlines this at build time, so rebuild after changing it.

## Accessibility

Keyboard focus is visible everywhere. The gallery lightbox is a native
`<dialog>` opened with `showModal()`, so focus trapping, `Escape` and
inertness come from the platform; arrow keys step between frames and clicking
the backdrop closes it. The mobile menu moves focus to its close button on open
and returns focus to the trigger on close.

## Known limitation: no prerendering

This is a client-rendered SPA. `dist/index.html` is an empty shell — all content
is built by JavaScript at runtime. Consequences:

- Search engines that execute JS will index it; anything that does not, will not.
- Social link previews fall back to the static `<meta>` tags in `index.html`,
  which are maintained by hand and do not reflect page content.
- First paint waits on a ~116 kB gzipped JS bundle.
- With JavaScript disabled, visitors get the `<noscript>` block only.

If this matters, add [prember](https://github.com/ef4/prember) for static
prerendering or FastBoot for SSR. Neither is wired up here.
