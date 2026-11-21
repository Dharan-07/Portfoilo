# Dharanish A — Portfolio

Personal site: backend engineering work, technical interests, and a visual
gallery for photography and cinematography.

```bash
npm install
npm run dev     # http://localhost:3000
npm run build   # production build (fully static)
```

## Stack

Next.js 16 (App Router) · TypeScript · Tailwind CSS v4 · shadcn/ui (Radix base)
· Framer Motion · Lucide icons.

## Design system

Dark only. Tokens live in `src/app/globals.css` under `@theme` — change a value
there and it propagates everywhere, including the shadcn primitives, which are
mapped onto the same palette.

| Token | Value | Use |
| --- | --- | --- |
| `ink` | `#0A0A0A` | page background |
| `surface` / `raise` | `#121212` / `#181818` | raised areas |
| `bone` | `#F2F0EB` | primary text |
| `ash` / `smoke` / `steel` | `#929292` / `#6A6A6A` / `#3D3D3D` | descending emphasis |
| `signal` | `#648CFF` | accent — used sparingly, on purpose |

Two typographic registers carry the two halves of the site. Engineering
sections use **Space Grotesk** with **JetBrains Mono** for metadata; the
creative sections and the closing invitation switch to **Instrument Serif**
italic. **Inter** sets body copy throughout.

Shared layout classes: `.shell` (page gutter), `.margins` (the narrow metadata
column plus content), `.meta` (mono marginalia). Custom utilities: `sensor-field`
(the hero's dot lattice), `film-grain`, `hairline-t`.

## Editing content

All copy and data is centralised in `src/data/` — no text is hard-coded in
components.

| File | Contents |
| --- | --- |
| `site.ts` | name, role, headline, links, availability, section index |
| `projects.ts` | the six projects, stacks, statuses, case studies |
| `interests.ts` | the five interest groups |
| `gallery.ts` | the visual gallery's frames |
| `exploring.ts` | the "Always in progress" journal entries |

### Adding your photography

Every frame in `src/data/gallery.ts` currently has `src: ""`, which renders a
generated placeholder labelled as empty. Nothing in the gallery claims to be
finished work until you replace it.

1. Drop image files into `public/visuals/`.
2. Set `src` and write an `alt` string:

```ts
{
  id: "f01",
  frame: "01",
  category: "Cinematic Frames",
  caption: "Night street, available light, shallow depth",
  aspect: "wide",
  src: "/visuals/frame-01.jpg",
  alt: "A wet street at night lit only by shopfronts",
  hue: 220,
}
```

`FrameImage` swaps to `next/image` automatically. `aspect` drives the frame's
footprint in the grid — `wide`, `landscape`, `square`, `portrait`, `tall` —
so varying it is what keeps the layout asymmetrical.

The About section's portrait slot is defined at the top of
`src/components/sections/About.tsx`; point its `src` at a real photograph the
same way.

### Project images and repository links

`repo` and `image` are empty strings for every project. The source link and the
image are omitted rather than guessed — fill them in with real URLs:

```ts
repo: "https://github.com/Dharan-07/galleryship",
image: "/projects/galleryship.jpg",
```

### Email

The Contact section hides the email row until you set it:

```bash
cp .env.example .env.local
# NEXT_PUBLIC_CONTACT_EMAIL=you@example.com
```

## Accessibility and motion

One orchestrated reveal on page load; everything after it is opacity-only.
`prefers-reduced-motion` is respected in CSS and read directly by the
`Reveal`, `Hero`, `Navbar` and `CaseStudy` components, which render static
markup when it is set. The gallery lightbox traps focus, closes on `Escape`,
and steps through frames with the arrow keys.
