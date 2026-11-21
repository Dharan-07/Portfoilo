import Image from "next/image";
import { cn } from "@/lib/utils";

export type Aspect = "wide" | "landscape" | "square" | "portrait" | "tall";

/** Anything that can be drawn as a frame — gallery entries and project stills. */
export type FrameLike = {
  frame: string;
  caption: string;
  aspect: Aspect;
  src: string;
  alt?: string;
  hue: number;
};

export const aspectClass: Record<Aspect, string> = {
  wide: "aspect-[21/9]",
  landscape: "aspect-[3/2]",
  square: "aspect-square",
  portrait: "aspect-[4/5]",
  tall: "aspect-[2/3]",
};

type FrameProps = {
  frame: FrameLike;
  className?: string;
  sizes?: string;
  priority?: boolean;
  /** Fills its parent instead of setting its own aspect ratio. */
  fill?: boolean;
  /** `contain` keeps the whole frame visible — used in the lightbox. */
  objectFit?: "cover" | "contain";
};

/**
 * Renders a real photograph once `frame.src` is set, and a generated
 * placeholder until then. The placeholder is labelled as empty on purpose —
 * nothing here should be mistaken for finished work.
 */
export function FrameImage({
  frame,
  className,
  sizes = "(min-width: 1024px) 45vw, 100vw",
  priority = false,
  fill = false,
  objectFit = "cover",
}: FrameProps) {
  const shape = fill ? "h-full w-full" : aspectClass[frame.aspect];

  if (frame.src) {
    return (
      <div
        className={cn("bg-surface relative overflow-hidden", shape, className)}
      >
        <Image
          src={frame.src}
          alt={frame.alt ?? frame.caption}
          fill
          sizes={sizes}
          priority={priority}
          className={objectFit === "contain" ? "object-contain" : "object-cover"}
        />
      </div>
    );
  }

  return (
    <div
      role="img"
      aria-label={`Empty frame ${frame.frame} — placeholder for: ${frame.caption}`}
      className={cn(
        "relative overflow-hidden",
        "ring-1 ring-inset ring-[rgba(242,240,235,0.08)]",
        shape,
        className,
      )}
      style={{
        background: `linear-gradient(${140 + (frame.hue % 70)}deg,
          hsl(${frame.hue} 16% 10%) 0%,
          hsl(${frame.hue} 10% 6%) 52%,
          #080808 100%)`,
      }}
    >
      <div
        aria-hidden
        className="absolute inset-0 opacity-70"
        style={{
          backgroundImage:
            "radial-gradient(circle at center, rgba(242,240,235,0.09) 0.5px, transparent 0.5px)",
          backgroundSize: "14px 14px",
          maskImage:
            "radial-gradient(ellipse 70% 60% at 50% 45%, #000 0%, transparent 75%)",
        }}
      />
      <div
        aria-hidden
        className="absolute inset-0 flex items-center justify-center"
      >
        <span className="font-mono text-meta text-bone/22 tracking-[0.22em] uppercase">
          {frame.frame} / empty
        </span>
      </div>
    </div>
  );
}
