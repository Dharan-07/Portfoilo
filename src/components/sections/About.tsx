import { SectionShell } from "@/components/ui/SectionShell";
import { Reveal } from "@/components/ui/Reveal";
import { FrameImage } from "@/components/ui/Frame";
import type { Frame } from "@/data/gallery";

/** Replace `src` with a real portrait, e.g. "/visuals/portrait.jpg". */
const portrait: Frame = {
  id: "portrait",
  frame: "00",
  category: "Photography",
  caption: "Portrait slot",
  aspect: "portrait",
  src: "",
  hue: 210,
};

export function About() {
  return (
    <SectionShell
      id="about"
      index="01"
      label="About"
      heading="Curious by nature. Building by practice."
    >
      <div className="grid gap-x-14 gap-y-16 lg:grid-cols-12">
        <div className="lg:col-span-7">
          <Reveal className="text-base text-ash max-w-[60ch] space-y-7">
            <p>
              I am a software developer who keeps wanting to open the lid. A
              working feature is satisfying, but what holds my attention is the
              layer underneath — how a request actually travels, where state is
              kept, what happens to a system when something it depended on stops
              answering. Most of what I know, I learned by building something
              that broke and then finding out why.
            </p>
            <p>
              In practice that means backend work: services and APIs, data
              models, and the infrastructure they sit on. It has also pulled me
              toward blockchain as a data problem rather than a financial one,
              and toward the serving side of AI — where inference belongs in a
              request path, and what it costs to put it there. I would not claim
              any of this as mastery. It is a list of things I have opened up and
              am still working through.
            </p>
            <p>
              Away from the terminal the same instinct points at a lens. I shoot
              stills, work on cinematic frames, and edit — and it turns out to be
              the same habit in a different medium: understanding why something
              works, then trying to reproduce it deliberately. Light has rules
              the way systems do, and learning to read them has made me a more
              patient engineer.
            </p>
          </Reveal>

          <Reveal delay={0.1}>
            <p className="font-editorial text-ash/90 mt-14 max-w-[36ch] text-[1.5rem] leading-[1.35] italic md:text-[1.75rem]">
              Two ways of paying attention to the same thing: how it works, and
              how it looks.
            </p>
          </Reveal>
        </div>

        <Reveal delay={0.12} className="lg:col-span-4 lg:col-start-9">
          <FrameImage
            frame={portrait}
            sizes="(min-width: 1024px) 30vw, 100vw"
          />
          <dl className="mt-5 space-y-2.5">
            <div className="flex items-baseline justify-between gap-4">
              <dt className="meta">Based in</dt>
              <dd className="text-micro text-ash">India</dd>
            </div>
            <div className="hairline-t flex items-baseline justify-between gap-4 pt-2.5">
              <dt className="meta">Focus</dt>
              <dd className="text-micro text-ash">Backend & systems</dd>
            </div>
            <div className="hairline-t flex items-baseline justify-between gap-4 pt-2.5">
              <dt className="meta">Also</dt>
              <dd className="text-micro text-ash">Photography, film</dd>
            </div>
          </dl>
        </Reveal>
      </div>
    </SectionShell>
  );
}
