import { SectionShell } from "@/components/ui/SectionShell";
import { Reveal } from "@/components/ui/Reveal";
import { exploring } from "@/data/exploring";

export function CurrentlyExploring() {
  return (
    <SectionShell
      id="exploring"
      index="05"
      label="Current"
      heading="Always in progress."
      lede="What I am reading into right now. It changes, which is rather the point."
    >
      <dl className="flex flex-col">
        {exploring.map((entry) => (
          <Reveal
            key={entry.id}
            as="div"
            className="hairline-t grid gap-x-14 gap-y-3 py-8 first:border-t-0 first:pt-0 lg:grid-cols-12"
          >
            <dt className="font-display text-bone lg:col-span-4 text-[1.0625rem] font-medium tracking-[-0.01em]">
              {entry.topic}
            </dt>
            <dd className="text-micro text-ash max-w-[56ch] lg:col-span-7 lg:col-start-6">
              {entry.note}
            </dd>
          </Reveal>
        ))}
      </dl>
    </SectionShell>
  );
}
