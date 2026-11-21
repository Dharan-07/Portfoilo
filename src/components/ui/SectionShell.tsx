import { cn } from "@/lib/utils";
import { Reveal } from "@/components/ui/Reveal";

type SectionShellProps = {
  id: string;
  /** Plate number in the margin — the page reads as an ordered document. */
  index: string;
  label: string;
  heading: string;
  /** Sits under the heading, at reading width. */
  lede?: string;
  children: React.ReactNode;
  className?: string;
  /** Creative sections switch to the editorial serif register. */
  register?: "technical" | "cinematic";
};

export function SectionShell({
  id,
  index,
  label,
  heading,
  lede,
  children,
  className,
  register = "technical",
}: SectionShellProps) {
  const cinematic = register === "cinematic";

  return (
    <section
      id={id}
      aria-labelledby={`${id}-heading`}
      className={cn("hairline-t scroll-mt-24 py-24 md:py-36", className)}
    >
      <div className="shell">
        <div className="margins">
          <div className="lg:sticky lg:top-28 lg:self-start">
            <p className="meta flex items-baseline gap-3 lg:flex-col lg:gap-2">
              <span className="text-bone/40 tabular-nums">{index}</span>
              <span>{label}</span>
            </p>
          </div>

          <div className="min-w-0">
            <Reveal>
              <h2
                id={`${id}-heading`}
                className={cn(
                  "max-w-[22ch]",
                  cinematic
                    ? "font-editorial text-section text-bone tracking-[-0.01em]"
                    : "text-section text-bone font-medium tracking-[-0.025em]",
                )}
              >
                {heading}
              </h2>
              {lede ? (
                <p
                  className={cn(
                    "mt-6 max-w-[58ch]",
                    cinematic
                      ? "text-lede font-editorial text-ash italic"
                      : "text-lede text-ash",
                  )}
                >
                  {lede}
                </p>
              ) : null}
            </Reveal>

            <div className="mt-14 md:mt-20">{children}</div>
          </div>
        </div>
      </div>
    </section>
  );
}
