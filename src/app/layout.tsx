import type { Metadata, Viewport } from "next";
import {
  Inter,
  Instrument_Serif,
  JetBrains_Mono,
  Space_Grotesk,
} from "next/font/google";
import "./globals.css";
import { site } from "@/data/site";

const spaceGrotesk = Space_Grotesk({
  variable: "--font-space-grotesk",
  subsets: ["latin"],
  display: "swap",
});

const inter = Inter({
  variable: "--font-inter",
  subsets: ["latin"],
  display: "swap",
});

const jetbrainsMono = JetBrains_Mono({
  variable: "--font-jetbrains-mono",
  subsets: ["latin"],
  display: "swap",
});

const instrumentSerif = Instrument_Serif({
  variable: "--font-instrument-serif",
  subsets: ["latin"],
  weight: "400",
  style: ["normal", "italic"],
  display: "swap",
});

const siteUrl = process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: {
    default: `${site.name} — Backend Engineer & Visual Storyteller`,
    template: `%s — ${site.name}`,
  },
  description:
    "Dharanish A is a software developer and backend engineer interested in distributed systems, blockchain infrastructure and AI inference — and in photography and cinematography away from the terminal.",
  keywords: [
    "Dharanish A",
    "backend engineer",
    "software developer",
    "distributed systems",
    "blockchain infrastructure",
    "cinematography",
    "photography",
  ],
  authors: [{ name: site.name, url: site.links.github }],
  creator: site.name,
  openGraph: {
    type: "website",
    url: siteUrl,
    title: `${site.name} — Backend Engineer & Visual Storyteller`,
    description: site.statement,
    siteName: site.name,
  },
  twitter: {
    card: "summary_large_image",
    title: `${site.name} — Backend Engineer & Visual Storyteller`,
    description: site.statement,
  },
  robots: { index: true, follow: true },
};

export const viewport: Viewport = {
  themeColor: "#0a0a0a",
  colorScheme: "dark",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html
      lang="en"
      className={`${spaceGrotesk.variable} ${inter.variable} ${jetbrainsMono.variable} ${instrumentSerif.variable} antialiased`}
    >
      <body className="bg-ink text-bone min-h-dvh">
        <a
          href="#main"
          className="focus-visible:bg-signal sr-only focus-visible:not-sr-only focus-visible:fixed focus-visible:top-4 focus-visible:left-4 focus-visible:z-200 focus-visible:px-4 focus-visible:py-2 focus-visible:font-mono focus-visible:text-meta focus-visible:tracking-widest focus-visible:text-[#050505] focus-visible:uppercase"
        >
          Skip to content
        </a>
        {children}
        <div
          aria-hidden
          className="film-grain pointer-events-none fixed inset-0 z-100 opacity-[0.035] mix-blend-screen"
        />
      </body>
    </html>
  );
}
