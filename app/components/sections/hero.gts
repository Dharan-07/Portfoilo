import type { TOC } from '@ember/component/template-only';
import { IconArrowUpRight } from 'dharanish-portfolio/components/icons';
import { site } from 'dharanish-portfolio/data/site';

export interface HeroSignature {
  Element: HTMLElement;
}

/**
 * The one orchestrated page-load sequence on the site. Framer Motion's staged
 * variants are replaced by CSS keyframes with arbitrary animation-delay
 * utilities; `prefers-reduced-motion` collapses them in tailwind.css.
 *
 * The two headline lines carry the thesis: the technical register in Space
 * Grotesk caps, the cinematic one in Instrument Serif italic.
 */
const Hero: TOC<HeroSignature> = <template>
  <section
    id="top"
    aria-labelledby="hero-heading"
    class="relative flex min-h-dvh flex-col overflow-hidden"
    ...attributes
  >
    <div aria-hidden="true" class="sensor-field absolute inset-0 -z-10"></div>

    <div class="shell flex flex-1 flex-col justify-end pt-28 pb-14 md:pb-20">
      {{! No max-width here: `ch` would resolve against this element's
          inherited 16px, not the display size on the spans below, and the
          wrappers' overflow-hidden would then clip the headline. }}
      <h1 id="hero-heading">
        <span class="block overflow-hidden pb-[0.06em]">
          <span
            class="hero-line font-display text-display text-bone block font-medium tracking-[-0.035em] uppercase [animation-delay:150ms]"
          >
            {{site.headlineTechnical}}
          </span>
        </span>
        <span class="block overflow-hidden pb-[0.08em] md:pl-[7%]">
          <span
            class="hero-line font-editorial text-display text-bone block tracking-[-0.015em] italic [animation-delay:280ms]"
          >
            {{site.headlineCinematic}}
          </span>
        </span>
      </h1>

      <p
        class="hero-fade text-lede text-ash mt-10 max-w-[46ch] md:mt-14 [animation-delay:720ms]"
      >
        {{site.statement}}
      </p>

      <div
        class="hero-fade mt-10 flex flex-wrap items-center gap-x-8 gap-y-4 [animation-delay:860ms]"
      >
        <a
          href={{site.github}}
          target="_blank"
          rel="noreferrer noopener"
          class="text-micro text-bone group inline-flex items-center gap-1.5 border-b border-[rgba(242,240,235,0.25)] pb-1 transition-colors duration-300 hover:border-[#648cff]"
        >
          GitHub
          <IconArrowUpRight
            class="text-smoke group-hover:text-signal size-3.5 transition-colors duration-300"
          />
        </a>
        <a
          href={{site.linkedin}}
          target="_blank"
          rel="noreferrer noopener"
          class="text-micro text-bone group inline-flex items-center gap-1.5 border-b border-[rgba(242,240,235,0.25)] pb-1 transition-colors duration-300 hover:border-[#648cff]"
        >
          LinkedIn
          <IconArrowUpRight
            class="text-smoke group-hover:text-signal size-3.5 transition-colors duration-300"
          />
        </a>
      </div>
    </div>

    {{! Slate strip — the identifying metadata, as on a film leader. }}
    <div
      class="hero-fade hairline-t relative shrink-0 [animation-delay:1000ms]"
    >
      <div class="shell flex items-center justify-between gap-6 py-5">
        <div class="flex min-w-0 flex-wrap items-baseline gap-x-6 gap-y-1">
          <p class="meta text-bone normal-case">{{site.name}}</p>
          <p class="meta">{{site.role}}</p>
          <p class="meta hidden lg:block">{{site.tagline}}</p>
        </div>

        <a
          href="#about"
          class="meta text-smoke hover:text-bone group inline-flex shrink-0 items-center gap-3 transition-colors duration-300"
        >
          <span class="hidden sm:inline">Scroll</span>
          <span
            aria-hidden="true"
            class="relative block h-7 w-px overflow-hidden bg-[rgba(242,240,235,0.16)]"
          >
            <span
              class="scroll-cue bg-signal absolute inset-x-0 block h-3"
            ></span>
          </span>
        </a>
      </div>
    </div>
  </section>
</template>;

export default Hero;
