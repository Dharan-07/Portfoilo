"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { ArrowLeft, ArrowRight, X } from "lucide-react";
import { cn } from "@/lib/utils";
import { SectionShell } from "@/components/ui/SectionShell";
import { Reveal } from "@/components/ui/Reveal";
import { FrameImage, type Aspect } from "@/components/ui/Frame";
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogTitle,
} from "@/components/ui/dialog";
import { frames, galleryCategories, type GalleryCategory } from "@/data/gallery";

/** Footprints vary per aspect so the grid never settles into a tidy rhythm. */
const span: Record<Aspect, string> = {
  wide: "col-span-2 lg:col-span-7",
  landscape: "col-span-2 lg:col-span-5",
  square: "col-span-1 lg:col-span-4",
  portrait: "col-span-1 lg:col-span-4",
  tall: "col-span-1 lg:col-span-3",
};

type Filter = GalleryCategory | "All";
const filters: Filter[] = ["All", ...galleryCategories];

export function Creative() {
  const [filter, setFilter] = useState<Filter>("All");
  const [openAt, setOpenAt] = useState<number | null>(null);

  const visible = useMemo(
    () => (filter === "All" ? frames : frames.filter((f) => f.category === filter)),
    [filter],
  );

  const step = useCallback(
    (delta: number) => {
      setOpenAt((current) => {
        if (current === null) return current;
        return (current + delta + visible.length) % visible.length;
      });
    },
    [visible.length],
  );

  useEffect(() => {
    if (openAt === null) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "ArrowRight") step(1);
      if (e.key === "ArrowLeft") step(-1);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [openAt, step]);

  const current = openAt === null ? null : visible[openAt];
  const counter =
    openAt === null
      ? ""
      : `${String(openAt + 1).padStart(2, "0")} / ${String(visible.length).padStart(2, "0")}`;

  return (
    <SectionShell
      id="visuals"
      index="04"
      label="Visuals"
      register="cinematic"
      heading="Beyond the screen."
      lede="Not everything is code. Some things are better captured through a lens."
    >
      <Reveal className="mb-10 flex flex-wrap items-center justify-between gap-x-10 gap-y-5">
        <div
          role="group"
          aria-label="Filter frames by category"
          className="flex flex-wrap items-center gap-x-6 gap-y-3"
        >
          {filters.map((f) => (
            <button
              key={f}
              type="button"
              onClick={() => {
                setFilter(f);
                setOpenAt(null);
              }}
              aria-pressed={filter === f}
              className={cn(
                "text-micro pb-1 transition-colors duration-300",
                filter === f
                  ? "text-bone border-b border-[rgba(100,140,255,0.6)]"
                  : "text-smoke hover:text-ash border-b border-transparent",
              )}
            >
              {f}
            </button>
          ))}
        </div>

        <p className="meta">
          {visible.length} {visible.length === 1 ? "frame" : "frames"}
        </p>
      </Reveal>

      {/* Stated plainly: nothing in this grid is finished work yet. */}
      <Reveal className="mb-12">
        <p className="text-micro text-smoke max-w-[62ch]">
          The grid below is a shot list, not a portfolio — every frame is an
          empty placeholder waiting on the photograph that belongs in it. Each
          caption describes what the slot is for.
        </p>
      </Reveal>

      <ul
        className="grid grid-cols-2 gap-2.5 lg:grid-cols-12"
        style={{ gridAutoFlow: "dense" }}
      >
        {visible.map((frame, i) => (
          <li key={frame.id} className={span[frame.aspect]}>
            <button
              type="button"
              onClick={() => setOpenAt(i)}
              aria-label={`Open frame ${frame.frame} — ${frame.caption}`}
              className="group focus-visible:outline-signal relative block w-full cursor-pointer overflow-hidden text-left focus-visible:outline-2 focus-visible:outline-offset-2"
            >
              <FrameImage
                frame={frame}
                sizes="(min-width: 1024px) 40vw, 50vw"
                className="transition-transform duration-[900ms] ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:scale-[1.025]"
              />

              <span
                aria-hidden
                className="pointer-events-none absolute inset-0 bg-gradient-to-t from-[rgba(5,5,5,0.85)] via-transparent to-transparent opacity-0 transition-opacity duration-500 group-hover:opacity-100"
              />
              <span className="pointer-events-none absolute inset-x-0 bottom-0 flex items-end justify-between gap-3 p-3 opacity-0 transition-opacity duration-500 group-hover:opacity-100 md:p-4">
                <span className="font-mono text-meta text-bone/85 max-w-[22ch] leading-snug">
                  {frame.caption}
                </span>
                <span className="font-mono text-meta text-signal tabular-nums">
                  {frame.frame}
                </span>
              </span>
            </button>
          </li>
        ))}
      </ul>

      <Dialog
        open={openAt !== null}
        onOpenChange={(next) => {
          if (!next) setOpenAt(null);
        }}
      >
        {current ? (
          <DialogContent
            variant="fullscreen"
            showCloseButton={false}
            overlayClassName="bg-[rgba(5,5,5,0.94)] supports-backdrop-filter:backdrop-blur-sm"
            className="bg-transparent"
          >
            <DialogTitle className="sr-only">
              Frame {current.frame} — {current.caption}
            </DialogTitle>

            <div className="flex shrink-0 items-center justify-between gap-6 px-5 py-4 md:px-8">
              <p className="meta tabular-nums">{counter}</p>
              <DialogClose
                aria-label="Close frame"
                className="text-ash hover:text-bone -mr-2 cursor-pointer p-2 transition-colors duration-300"
              >
                <X className="size-5" strokeWidth={1.5} />
              </DialogClose>
            </div>

            <div className="flex min-h-0 flex-1 items-center justify-center px-5 pb-2 md:px-16">
              <FrameImage
                key={current.id}
                frame={current}
                fill
                objectFit="contain"
                sizes="100vw"
                className="max-h-full"
              />
            </div>

            <div className="flex shrink-0 flex-wrap items-center justify-between gap-x-8 gap-y-4 px-5 py-5 md:px-8 md:py-7">
              <div className="min-w-0">
                <p className="font-editorial text-bone text-[1.25rem] italic md:text-[1.5rem]">
                  {current.caption}
                </p>
                <p className="meta mt-2">{current.category}</p>
              </div>

              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => step(-1)}
                  aria-label="Previous frame"
                  className="text-ash hover:text-bone hover:border-hairline-strong cursor-pointer border border-[rgba(242,240,235,0.12)] p-3 transition-colors duration-300"
                >
                  <ArrowLeft className="size-4" strokeWidth={1.5} />
                </button>
                <button
                  type="button"
                  onClick={() => step(1)}
                  aria-label="Next frame"
                  className="text-ash hover:text-bone hover:border-hairline-strong cursor-pointer border border-[rgba(242,240,235,0.12)] p-3 transition-colors duration-300"
                >
                  <ArrowRight className="size-4" strokeWidth={1.5} />
                </button>
              </div>
            </div>
          </DialogContent>
        ) : null}
      </Dialog>
    </SectionShell>
  );
}
