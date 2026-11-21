"use client";

import { useEffect, useState } from "react";
import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { Menu, X } from "lucide-react";
import { cn } from "@/lib/utils";
import { sections, site } from "@/data/site";

const navItems = sections.filter(
  (s): s is typeof s & { nav: string } => s.nav !== null,
);

export function Navbar() {
  const [scrolled, setScrolled] = useState(false);
  const [active, setActive] = useState<string>("");
  const [open, setOpen] = useState(false);
  const reduced = useReducedMotion();

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 24);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        const visible = entries
          .filter((e) => e.isIntersecting)
          .sort((a, b) => b.intersectionRatio - a.intersectionRatio)[0];
        if (visible) setActive(visible.target.id);
      },
      { rootMargin: "-20% 0px -65% 0px", threshold: [0.05, 0.3, 0.6] },
    );

    for (const s of sections) {
      const el = document.getElementById(s.id);
      if (el) observer.observe(el);
    }
    return () => observer.disconnect();
  }, []);

  // Lock the page behind the mobile overlay.
  useEffect(() => {
    document.body.style.overflow = open ? "hidden" : "";
    return () => {
      document.body.style.overflow = "";
    };
  }, [open]);

  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setOpen(false);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open]);

  return (
    <>
      <header
        className={cn(
          "fixed inset-x-0 top-0 z-60 transition-colors duration-500",
          scrolled
            ? "border-b border-[rgba(242,240,235,0.09)] bg-[rgba(10,10,10,0.72)] backdrop-blur-xl"
            : "border-b border-transparent",
        )}
      >
        <div className="shell flex h-16 items-center justify-between gap-6 md:h-20">
          <a
            href="#top"
            className="group flex items-baseline gap-2.5 font-display text-micro tracking-[0.1em] whitespace-nowrap"
          >
            <span className="text-bone">{site.initial}</span>
            <span aria-hidden className="text-steel">
              /
            </span>
            <span className="text-ash group-hover:text-bone transition-colors duration-300">
              {site.shortName.toUpperCase()}
            </span>
          </a>

          <nav aria-label="Sections" className="hidden items-center md:flex">
            <ul className="flex items-center gap-8">
              {navItems.map((item) => (
                <li key={item.id}>
                  <a
                    href={`#${item.id}`}
                    aria-current={active === item.id ? "true" : undefined}
                    className={cn(
                      "text-micro relative py-1 transition-colors duration-300",
                      active === item.id
                        ? "text-bone"
                        : "text-ash hover:text-bone",
                    )}
                  >
                    {item.nav}
                    {active === item.id ? (
                      <span
                        aria-hidden
                        className="bg-signal absolute -bottom-0.5 left-0 h-px w-full"
                      />
                    ) : null}
                  </a>
                </li>
              ))}
            </ul>

            <span
              aria-hidden
              className="bg-hairline mx-7 h-4 w-px shrink-0"
            />

            <p className="meta flex items-center gap-2 whitespace-nowrap">
              <span className="relative flex size-1.5 shrink-0">
                {!reduced ? (
                  <span className="bg-signal absolute inline-flex size-full animate-ping rounded-full opacity-60" />
                ) : null}
                <span className="bg-signal relative inline-flex size-1.5 rounded-full" />
              </span>
              <span className="text-ash normal-case">{site.availability}</span>
            </p>
          </nav>

          <button
            type="button"
            onClick={() => setOpen(true)}
            aria-label="Open menu"
            aria-expanded={open}
            className="text-ash hover:text-bone -mr-2 p-2 transition-colors md:hidden"
          >
            <Menu className="size-5" strokeWidth={1.5} />
          </button>
        </div>
      </header>

      <AnimatePresence>
        {open ? (
          <motion.div
            role="dialog"
            aria-modal="true"
            aria-label="Menu"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.3, ease: [0.16, 1, 0.3, 1] }}
            className="bg-ink fixed inset-0 z-80 md:hidden"
          >
            <div className="shell flex h-16 items-center justify-between">
              <span className="font-display text-micro text-ash tracking-[0.1em]">
                {site.initial} / {site.shortName.toUpperCase()}
              </span>
              <button
                type="button"
                onClick={() => setOpen(false)}
                aria-label="Close menu"
                autoFocus
                className="text-ash hover:text-bone -mr-2 p-2 transition-colors"
              >
                <X className="size-5" strokeWidth={1.5} />
              </button>
            </div>

            <nav aria-label="Sections" className="shell mt-16">
              <ul className="flex flex-col">
                {navItems.map((item) => (
                  <li
                    key={item.id}
                    className="border-b border-[rgba(242,240,235,0.09)]"
                  >
                    <a
                      href={`#${item.id}`}
                      onClick={() => setOpen(false)}
                      className="font-display text-bone flex items-baseline gap-5 py-5 text-[1.75rem] tracking-[-0.02em]"
                    >
                      <span className="meta text-steel">{item.index}</span>
                      {item.nav}
                    </a>
                  </li>
                ))}
              </ul>

              <p className="meta mt-12 flex items-center gap-2">
                <span className="bg-signal inline-flex size-1.5 rounded-full" />
                <span className="text-ash normal-case">
                  {site.availability}
                </span>
              </p>
            </nav>
          </motion.div>
        ) : null}
      </AnimatePresence>
    </>
  );
}
