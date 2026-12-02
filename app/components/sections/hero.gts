import Component from '@glimmer/component';
import { service } from '@ember/service';
import {
  IconSparkle,
  IconArrowDown,
  IconArrowUpRight,
} from 'dharanish-portfolio/components/icons';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';

export interface HeroSignature {
  Element: HTMLElement;
}

export default class Hero extends Component<HeroSignature> {
  @service declare portfolioData: PortfolioDataService;

  get site() {
    return this.portfolioData.site;
  }

  <template>
    <section
      id="top"
      aria-labelledby="hero-heading"
      class="relative flex min-h-screen flex-col justify-between overflow-hidden bg-[#0f3d3a] text-cream"
      ...attributes
    >
      {{! Background subtle lattice overlay }}
      <div
        aria-hidden="true"
        class="sensor-field pointer-events-none absolute inset-0 -z-10 opacity-30"
      ></div>

      {{! Main Content Container }}
      <div
        class="shell relative z-10 flex flex-1 flex-col justify-center pt-24 pb-12 sm:pt-28 lg:pt-32"
      >
        {{! Semantic Heading for Screen Readers and Acceptance Tests }}
        <div id="hero-heading" class="sr-only">
          <span>{{this.site.headlineTechnical}}</span>
          <span>{{this.site.headlineCinematic}}</span>
        </div>

        {{! Subtitle Bar }}
        <div
          class="hero-fade mb-2 flex flex-wrap items-center gap-3 [animation-delay:100ms]"
        >
          <span
            class="font-display text-xs font-semibold tracking-widest text-[#e5a93b] uppercase"
          >
            {{this.site.headlineTechnical}}
          </span>
          <span class="text-cream/30">&bull;</span>
          <span
            class="font-editorial text-sm tracking-wide text-cream/80 italic"
          >
            {{this.site.headlineCinematic}}
          </span>
        </div>

        {{! Giant Stacked Typography + Overlapping Photo + Links }}
        <div class="relative mt-2 flex items-center">
          {{! Overlapping Portrait Photo Card — larger, shifted further left }}
          <div
            class="hero-fade relative z-10 shrink-0 -ml-3 sm:-ml-5 md:-ml-8 lg:-ml-12 [animation-delay:200ms]"
          >
            {{! Floating Sparkle Stars around photo }}
            <div
              class="pointer-events-none absolute -top-6 -left-4 z-30 flex items-start gap-1"
            >
              <IconSparkle
                class="size-8 animate-pulse text-[#e5a93b] drop-shadow-md sm:size-10"
              />
              <IconSparkle
                class="mt-5 size-3.5 text-[#e5a93b] opacity-80 sm:size-4.5"
              />
            </div>
            <div class="pointer-events-none absolute -right-3 -bottom-5 z-30">
              <IconSparkle class="size-5 text-[#e5a93b] opacity-70" />
            </div>

            {{! Bordo offset backdrop shadow }}
            <div
              aria-hidden="true"
              class="absolute top-3 left-3 h-full w-full bg-[#710508] sm:top-4 sm:left-4"
            ></div>

            {{! Photo - bigger and shifted left }}
            <img
              src="/visuals/dharanish-hero.jpg"
              alt="Dharanish A — cinematic portrait"
              class="relative z-10 h-72 w-56 object-cover shadow-2xl sm:h-96 sm:w-72 md:h-[28rem] md:w-80 lg:h-[32rem] lg:w-96 xl:h-[36rem] xl:w-[26rem] 2xl:h-[38rem] 2xl:w-[28rem]"
              loading="eager"
            />
          </div>

          {{! Stacked Typography Layer — positioned on the right side of the photo, covering exactly 4px (-ml-1 = -4px) over the image }}
          <div
            aria-hidden="true"
            class="hero-fade relative z-20 -ml-1 shrink-0 pointer-events-none select-none font-editorial font-bold uppercase leading-[0.88] tracking-tight [animation-delay:150ms]"
          >
            {{! Row 1: Solid Cream }}
            <div
              class="text-4xl text-[#ece6df] sm:text-6xl md:text-7xl lg:text-[7rem] xl:text-[8rem]"
            >
              ENGINEERING
            </div>
            {{! Row 2: Hollow Gold Outline }}
            <div
              class="text-outline-gold text-4xl sm:text-6xl md:text-7xl lg:text-[7rem] xl:text-[8rem]"
            >
              SYSTEMS
            </div>
            {{! Row 3: Hollow Gold Outline }}
            <div
              class="text-outline-gold text-4xl sm:text-6xl md:text-7xl lg:text-[7rem] xl:text-[8rem]"
            >
              CAPTURING
            </div>
            {{! Row 4: Hollow Gold Outline }}
            <div
              class="text-outline-gold text-4xl sm:text-6xl md:text-7xl lg:text-[7rem] xl:text-[8rem]"
            >
              PERSPECTIVES
            </div>
          </div>

          {{! Right Side: Clean Overlapping Handle Links }}
          <div
            class="hero-fade absolute inset-y-0 right-0 z-30 hidden md:flex flex-col justify-center space-y-3 font-mono text-base text-cream lg:mr-8 xl:mr-16 lg:text-xl [animation-delay:500ms]"
          >
            <div>
              <a
                href={{this.site.github}}
                target="_blank"
                rel="noreferrer noopener"
                class="group flex items-center gap-2 text-cream/90 transition-colors hover:text-[#e5a93b]"
              >
                <span class="font-bold text-[#e5a93b]">GH:</span>
                <span
                  class="underline decoration-cream/30 group-hover:decoration-[#e5a93b]"
                >/{{this.site.githubHandle}}</span>
                <IconArrowUpRight
                  class="size-4 opacity-70 transition-transform group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:opacity-100"
                />
              </a>
            </div>
            <div>
              <a
                href={{this.site.linkedin}}
                target="_blank"
                rel="noreferrer noopener"
                class="group flex items-center gap-2 text-cream/90 transition-colors hover:text-[#e5a93b]"
              >
                <span class="font-bold text-[#e5a93b]">LI:</span>
                <span
                  class="underline decoration-cream/30 group-hover:decoration-[#e5a93b]"
                >/{{this.site.linkedinHandle}}</span>
                <IconArrowUpRight
                  class="size-4 opacity-70 transition-transform group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:opacity-100"
                />
              </a>
            </div>
            <div class="flex items-center gap-2 text-cream/80">
              <span class="font-bold text-[#e5a93b]">SYS:</span>
              <span class="text-sm lg:text-base">Backend &amp; Distributed</span>
            </div>
          </div>
        </div>
      </div>

      {{! Lower Dark Horizon Split Bar }}
      <div
        class="hero-fade relative z-10 bg-[#142220] py-6 [animation-delay:700ms]"
      >
        <div
          class="shell flex flex-col items-start justify-between gap-6 md:flex-row md:items-center"
        >
          {{! Bottom-Left Bio Statement (Matches Reference Image) }}
          <p
            class="max-w-xl text-xs leading-relaxed text-cream/90 sm:text-sm md:max-w-2xl"
          >
            {{this.site.statement}}
            I approach problems in a rational, pragmatic way and build reliable,
            well-reasoned distributed solutions.
          </p>

          {{! Scroll Indicator Cue }}
          <div class="flex w-full items-center justify-center md:w-auto">
            <a
              href="#about"
              aria-label="Scroll to About section"
              class="group flex size-12 cursor-pointer items-center justify-center rounded-full bg-[#e5a93b] text-[#142220] shadow-md transition-all duration-300 hover:scale-110 hover:bg-[#f5dabf]"
            >
              <IconArrowDown
                class="size-5 transition-transform group-hover:translate-y-0.5"
              />
            </a>
          </div>
        </div>
      </div>
    </section>
  </template>
}
