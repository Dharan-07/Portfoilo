<div align="center">

```
================================================================================
  [ SPEC SHEET // REPOSITORY ]   DHARANISH A   //   PORTFOLIO ENGINE
================================================================================
  EMBER 7 OCTANE  |  VITE 8 + EMBROIDER  |  SUPABASE RLS  |  TAILWIND CSS V4
================================================================================
```

# Dharanish A — Portfolio & Perspectives

### `Engineering systems. Capturing perspectives.`

<p align="center">
  <img src="https://img.shields.io/badge/Ember-7.0_Octane-710508?style=for-the-badge&logo=emberdotjs&logoColor=ece6df" alt="Ember 7" />
  <img src="https://img.shields.io/badge/TypeScript-Strict_Mode-0f3d3a?style=for-the-badge&logo=typescript&logoColor=ece6df" alt="TypeScript" />
  <img src="https://img.shields.io/badge/Supabase-Database_&_Storage-142220?style=for-the-badge&logo=supabase&logoColor=ece6df" alt="Supabase" />
  <img src="https://img.shields.io/badge/Vite-Bundler_8-710508?style=for-the-badge&logo=vite&logoColor=ece6df" alt="Vite" />
  <img src="https://img.shields.io/badge/Tailwind-CSS_v4-0f3d3a?style=for-the-badge&logo=tailwindcss&logoColor=ece6df" alt="Tailwind" />
  <img src="https://img.shields.io/badge/Tests-11_Passed_in_Chrome-142220?style=for-the-badge&logo=googlechrome&logoColor=ece6df" alt="Acceptance Tests" />
</p>

---

</div>

A high-performance personal portfolio, architecture spec sheet, and contact sheet visual gallery built with **Ember 7 (strict-mode `.gts`)**, **Vite 8 + Embroider**, **Tailwind CSS v4**, and **Supabase Database & Cloud Storage with Row Level Security (RLS)**.

Designed around a dual-register identity:

1. **Technical Register**: Space Grotesk + JetBrains Mono, telemetry marginalia, high-throughput systems.
2. **Cinematic Register**: Instrument Serif italic, available light, 35mm optical framing.

---

## ⚡ Quickstart

```bash
# 1. Install dependencies
npm install

# 2. Run local development server (Vite + Embroider)
npm start
# -> http://localhost:4200

# 3. Run backend REST API (optional)
npm run server
# -> http://localhost:3001

# 4. Run local database GUI (Prisma Studio)
npm run prisma:studio
# -> http://localhost:5555

# 5. Production build into dist/
npm run build

# 6. Run acceptance tests in headless Chrome
npm test

# 7. Run full lint suite (CSS, Prettier, Templates, ESLint, Glint)
npm run lint
```

---

## 📐 Architecture & Layout

```
portfolio/
├── app/
│   ├── components/
│   │   ├── case-study.gts          # Expand/collapse disclosure (grid-template-rows animation)
│   │   ├── frame-image.gts         # Photo frame or generated empty placeholder
│   │   ├── icons.gts               # Inlined Lucide SVG paths (zero icon dependencies)
│   │   ├── nav-bar.gts             # Sticky nav with positional line-of-sight tracking
│   │   ├── section-shell.gts       # Shared spec frame: index, margins, and headings
│   │   └── sections/
│   │       ├── hero.gts            # Section 00: Overview & typography
│   │       ├── about.gts           # Section 01: Narrative, timeline & toolkit
│   │       ├── engineering.gts     # Section 02: Interactive filter & skill matrix
│   │       ├── projects.gts        # Section 03: Selected shipments & case studies
│   │       ├── creative.gts        # Section 04: Visual contact sheet & native <dialog> lightbox
│   │       ├── currently-exploring.gts # Section 05: Reading & research journal
│   │       └── contact.gts         # Section 06: Telemetry & communication channels
│   ├── data/                       # All copy and structured data (projects, frames, skills)
│   ├── services/
│   │   ├── auth.ts                 # Custom authentication & session manager
│   │   ├── portfolio-data.ts       # Central data cache with Supabase synchronization
│   │   └── supabase.ts             # Cloud PostgreSQL and Storage client
│   ├── styles/
│   │   └── tailwind.css            # Complete design system tokens (@theme)
│   └── templates/
│       ├── application.gts         # Single-page route composition
│       └── admin.gts               # In-app administration dashboard (/admin)
├── backend/                        # Backend REST API, Prisma ORM, and schema
│   ├── api/                        # Modular endpoints (projects, gallery, site, interests)
│   ├── prisma/
│   │   └── schema.prisma           # Postgres database schema
│   ├── prisma.config.ts            # Prisma 7 configuration file
│   └── server.mjs                  # Node.js native HTTP server
├── public/
│   ├── fonts/                      # Self-hosted WOFF2 fonts (no Google Fonts CDN flash)
│   ├── visuals/                    # Compressed photographs & portrait stills
│   ├── og-image.png                # 1200x630px social preview card
│   └── favicon.*                   # Complete favicon suite (.ico, .png, .svg)
└── tests/
    └── acceptance/
        └── portfolio-test.ts       # 11 browser acceptance tests running in headless Chrome
```

---

## 🎨 Design System & Color Palette

The visual identity is defined in `app/styles/tailwind.css` under `@theme`:

| Token                   | Hex       | Role in Design                                     |
| :---------------------- | :-------- | :------------------------------------------------- |
| **`header` / `signal`** | `#710508` | Oxblood header bar, active badges, and focus rings |
| **`green`**             | `#0f3d3a` | Deep forest overlay & sensor field accents         |
| **`ink` / `cream`**     | `#ece6df` | Main document background                           |
| **`bone`**              | `#142220` | Primary display & typography body text             |
| **`ash`**               | `#475a57` | Secondary text (WCAG AA compliant: 6.36:1)         |
| **`smoke`**             | `#5f706e` | Metadata marginalia & tags (WCAG AA compliant)     |
| **`steel`**             | `#8e9e9c` | Subtle line borders and plate numbering            |

### Typographic Hierarchy

- **Technical Register**: `Space Grotesk` (Section headings) & `JetBrains Mono` (Metadata, indices, and timestamps).
- **Cinematic Register**: `Instrument Serif` (Italic editorial accents).
- **Body & Prose**: `Inter` (Optimized line heights and fluid sizing).

---

## 🛡️ Security & Cloud Storage (Supabase)

- **Row Level Security (RLS)**: PostgreSQL tables are locked down with fine-grained policies:
  - **Public Read (`SELECT`)**: Visitors can view projects, gallery frames, exploring entries, and site settings.
  - **Authenticated Write (`ALL`)**: Only authenticated administrators can create, update, or delete content.
  - **Admin Users Table**: Fully secured from public internet queries.
- **Supabase Cloud Storage (`portfolio-assets`)**:
  - `/portrait`: Section 01 About headshots.
  - `/projects`: Project stills and architecture diagrams.
  - `/gallery`: 35mm and medium-format photo frames.
  - `/documents`: Downloadable PDF resumes and CVs.

---

## 🛠️ In-App Admin Dashboard (`/admin`)

Access the custom administrative suite at `/admin`:

- **Projects Manager**: Add, edit, reorder, or delete projects with live case-study disclosures.
- **Visuals Manager**: Upload photography frames directly to Supabase Storage with aspect-ratio management.
- **Interests Matrix**: Toggle skills between `worked` (_built with this_) and `exploring` (_currently learning_).
- **Site Profile**: Edit hero headlines, bio narrative HTML, experience timeline, and contact channels.
- **1-Click Sync**: Persists updates to Supabase PostgreSQL and local storage in real time.

---

## 🧪 Testing & Verification

11 automated acceptance tests run in real headless Chrome via Testem:

- **Section Integrity**: Every section is mounted, labeled, and accessible.
- **Data Veracity**: Asserts no fake repository URLs or fabricated images are rendered.
- **Placeholders**: Confirms empty photo frames announce themselves as placeholders.
- **Case Studies**: Verifies smooth grid height animations on disclosure triggers.
- **Gallery Lightbox**: Tests native `<dialog>` opening, keyboard arrow stepping, and backdrop click closing.
- **Design Tokens**: Asserts computed styles for background colors and font families.
- **Admin Flow**: Tests authentication and dashboard tab navigation.

```bash
npm test        # Run tests in headless Chrome
npm run lint    # Run 5 linters (Prettier, Stylelint, TemplateLint, ESLint, Glint)
```

---

<div align="center">
  <sub><code>DHARANISH A // REPOSITORY SPECIFICATION // 2026</code></sub>
</div>
