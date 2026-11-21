import type { TOC } from '@ember/component/template-only';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import FrameImage from 'dharanish-portfolio/components/frame-image';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import { portraitFrame } from 'dharanish-portfolio/data/gallery';

export interface AboutSignature {
  Element: HTMLElement;
}

const About: TOC<AboutSignature> = <template>
  <SectionShell
    @id="about"
    @index="01"
    @label="About"
    @heading="Curious by nature. Building by practice."
    ...attributes
  >
    <div class="grid gap-x-14 gap-y-16 lg:grid-cols-12">
      <div class="lg:col-span-7">
        <div
          data-reveal
          {{reveal}}
          class="text-base text-ash max-w-[60ch] space-y-7"
        >
          <p>
            I am a software developer who keeps wanting to open the lid. A
            working feature is satisfying, but what holds my attention is the
            layer underneath — how a request actually travels, where state is
            kept, what happens to a system when something it depended on stops
            answering. Most of what I know, I learned by building something that
            broke and then finding out why.
          </p>
          <p>
            In practice that means backend work: services and APIs, data models,
            and the infrastructure they sit on. It has also pulled me toward
            blockchain as a data problem rather than a financial one, and toward
            the serving side of AI — where inference belongs in a request path,
            and what it costs to put it there. I would not claim any of this as
            mastery. It is a list of things I have opened up and am still
            working through.
          </p>
          <p>
            Away from the terminal the same instinct points at a lens. I shoot
            stills, work on cinematic frames, and edit — and it turns out to be
            the same habit in a different medium: understanding why something
            works, then trying to reproduce it deliberately. Light has rules the
            way systems do, and learning to read them has made me a more patient
            engineer.
          </p>
        </div>

        <div data-reveal {{reveal delay=100}}>
          <p
            class="font-editorial text-ash/90 mt-14 max-w-[36ch] text-[1.5rem] leading-[1.35] italic md:text-[1.75rem]"
          >
            Two ways of paying attention to the same thing: how it works, and
            how it looks.
          </p>
        </div>
      </div>

      <div
        data-reveal
        {{reveal delay=120}}
        class="lg:col-span-4 lg:col-start-9"
      >
        <FrameImage @frame={{portraitFrame}} />

        <dl class="mt-5 space-y-2.5">
          <div class="flex items-baseline justify-between gap-4">
            <dt class="meta">Based in</dt>
            <dd class="text-micro text-ash">India</dd>
          </div>
          <div
            class="hairline-t flex items-baseline justify-between gap-4 pt-2.5"
          >
            <dt class="meta">Focus</dt>
            <dd class="text-micro text-ash">Backend &amp; systems</dd>
          </div>
          <div
            class="hairline-t flex items-baseline justify-between gap-4 pt-2.5"
          >
            <dt class="meta">Also</dt>
            <dd class="text-micro text-ash">Photography, film</dd>
          </div>
        </dl>
      </div>
    </div>
  </SectionShell>
</template>;

export default About;
