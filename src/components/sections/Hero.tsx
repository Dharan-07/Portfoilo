"use client";

import { motion, useReducedMotion } from "framer-motion";
import { ArrowUpRight } from "lucide-react";
import { site } from "@/data/site";

const EASE = [0.16, 1, 0.3, 1] as const;

export function Hero() {
  const reduced = useReducedMotion();

  // One orchestrated page-load sequence. Everything else on the page is
  // opacity-only, so this is the only place with staged motion.
  const line = (delay: number) =>
    reduced
      ? {}
      : {
          initial: { y: "110%" },
          animate: { y: "0%" },
          transition: { duration: 1.15, delay, ease: EASE },
        };

  const fade = (delay: number) =>
    reduced
      ? {}
      : {
          initial: { opacity: 0 },
          animate: { opacity: 1 },
          transition: { duration: 1, delay, ease: EASE },
        };

  return (
    <section
      id="top"
      aria-labelledby="hero-heading"
      className="relative flex min-h-dvh flex-col overflow-hidden"
    >
      <div aria-hidden className="sensor-field absolute inset-0 -z-10" />

      <div className="shell flex flex-1 flex-col justify-end pt-28 pb-14 md:pb-20">
        <h1 id="hero-heading" className="max-w-[18ch]">
          <span className="block overflow-hidden pb-[0.06em]">
            <motion.span
              {...line(0.15)}
              className="font-display text-display text-bone block font-medium tracking-[-0.035em] uppercase"
            >
              {site.headline[0]}
            </motion.span>
          </span>
          <span className="block overflow-hidden pb-[0.08em] md:pl-[7%]">
            <motion.span
              {...line(0.28)}
              className="font-editorial text-display text-bone block tracking-[-0.015em] italic"
            >
              {site.headline[1]}
            </motion.span>
          </span>
        </h1>

        <motion.p
          {...fade(0.72)}
          className="text-lede text-ash mt-10 max-w-[46ch] md:mt-14"
        >
          {site.statement}
        </motion.p>

        <motion.div
          {...fade(0.86)}
          className="mt-10 flex flex-wrap items-center gap-x-8 gap-y-4"
        >
          <a
            href={site.links.github}
            target="_blank"
            rel="noreferrer noopener"
            className="text-micro text-bone group inline-flex items-center gap-1.5 border-b border-[rgba(242,240,235,0.25)] pb-1 transition-colors duration-300 hover:border-[#648cff]"
          >
            GitHub
            <ArrowUpRight
              aria-hidden
              className="text-smoke group-hover:text-signal size-3.5 transition-colors duration-300"
              strokeWidth={1.5}
            />
          </a>
          <a
            href={site.links.linkedin}
            target="_blank"
            rel="noreferrer noopener"
            className="text-micro text-bone group inline-flex items-center gap-1.5 border-b border-[rgba(242,240,235,0.25)] pb-1 transition-colors duration-300 hover:border-[#648cff]"
          >
            LinkedIn
            <ArrowUpRight
              aria-hidden
              className="text-smoke group-hover:text-signal size-3.5 transition-colors duration-300"
              strokeWidth={1.5}
            />
          </a>
        </motion.div>
      </div>

      {/* Slate strip — the identifying metadata, as on a film leader. */}
      <motion.div
        {...fade(1)}
        className="hairline-t relative shrink-0"
      >
        <div className="shell flex items-center justify-between gap-6 py-5">
          <div className="flex min-w-0 flex-wrap items-baseline gap-x-6 gap-y-1">
            <p className="meta text-bone normal-case">{site.name}</p>
            <p className="meta">{site.role}</p>
            <p className="meta hidden lg:block">{site.tagline}</p>
          </div>

          <a
            href="#about"
            className="meta text-smoke hover:text-bone group inline-flex shrink-0 items-center gap-3 transition-colors duration-300"
          >
            <span className="hidden sm:inline">Scroll</span>
            <span
              aria-hidden
              className="relative block h-7 w-px overflow-hidden bg-[rgba(242,240,235,0.16)]"
            >
              {!reduced ? (
                <motion.span
                  className="bg-signal absolute inset-x-0 block h-3"
                  animate={{ y: ["-100%", "233%"] }}
                  transition={{
                    duration: 2.6,
                    repeat: Infinity,
                    ease: "easeInOut",
                    repeatDelay: 0.5,
                  }}
                />
              ) : null}
            </span>
          </a>
        </div>
      </motion.div>
    </section>
  );
}
