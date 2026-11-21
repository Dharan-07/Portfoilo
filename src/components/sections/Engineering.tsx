import { cn } from "@/lib/utils";
import { SectionShell } from "@/components/ui/SectionShell";
import { Reveal } from "@/components/ui/Reveal";
import { interestGroups } from "@/data/interests";

/** Underlined means hands-on; plain means still reading into it. */
function itemStyle(familiarity: "worked" | "exploring") {
  return familiarity === "worked"
    ? "text-bone border-b border-[rgba(100,140,255,0.45)] pb-0.5"
    : "text-smoke";
}

export function Engineering() {
  return (
    <SectionShell
      id="engineering"
      index="02"
      label="Interests"
      heading="Things I explore."
      lede="A map of where my attention goes, not a claim to have finished any of it."
    >
      <Reveal className="mb-16 flex flex-wrap items-center gap-x-8 gap-y-3">
        <span className="meta">Reading the list</span>
        <span className="flex flex-wrap items-center gap-x-7 gap-y-3">
          <span className={cn("text-micro", itemStyle("worked"))}>
            built with this
          </span>
          <span className={cn("text-micro", itemStyle("exploring"))}>
            currently learning
          </span>
        </span>
      </Reveal>

      <div className="flex flex-col">
        {interestGroups.map((group) => (
          <Reveal
            key={group.id}
            as="div"
            className="hairline-t grid gap-x-14 gap-y-6 py-10 first:border-t-0 first:pt-0 lg:grid-cols-12"
          >
            <div className="lg:col-span-4">
              <h3 className="font-display text-title text-bone font-medium tracking-[-0.02em]">
                {group.title}
              </h3>
              <p className="text-micro text-smoke mt-3 max-w-[38ch]">
                {group.note}
              </p>
            </div>

            <ul className="flex flex-wrap items-baseline gap-x-7 gap-y-4 lg:col-span-7 lg:col-start-6 lg:pt-1.5">
              {group.items.map((item) => (
                <li
                  key={item.name}
                  className={cn("text-micro", itemStyle(item.familiarity))}
                >
                  {item.name}
                </li>
              ))}
            </ul>
          </Reveal>
        ))}
      </div>
    </SectionShell>
  );
}
