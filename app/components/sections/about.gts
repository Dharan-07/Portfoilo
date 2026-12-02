import Component from '@glimmer/component';
import { service } from '@ember/service';
import { htmlSafe } from '@ember/template';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';

export interface AboutSignature {
  Element: HTMLElement;
}

export default class About extends Component<AboutSignature> {
  @service declare portfolioData: PortfolioDataService;

  get greetingSafe() {
    return htmlSafe(
      this.portfolioData.site.aboutGreeting ||
        'Hey! I\'m <span class="text-[#710508]">Dharanish</span>',
    );
  }

  get storySafe() {
    return htmlSafe(
      this.portfolioData.site.aboutStory ||
        `<p>Whether profiling a backend service under load, tracing an RPC call, or framing light on a sidewalk, I am always dissecting or creating something.</p><p class="mt-4">I focus on <strong class="text-[#142220]">distributed systems, blockchain infrastructure, and high-throughput pipelines</strong>. Most of what I know came from breaking things and finding out why.</p><p class="mt-4">Away from the terminal, I frame light through a 35mm lens. Learning its rules makes me a more disciplined engineer.</p>`,
    );
  }

  get experienceSafe() {
    return htmlSafe(
      this.portfolioData.site.aboutExperience ||
        `<div><div class="flex items-baseline gap-2"><span class="font-mono text-sm font-bold text-[#710508]">2026</span><span class="font-medium text-sm text-[#142220]">EVM &amp; Indexing</span></div><p class="mt-1 text-xs sm:text-[0.8125rem] text-[#5f706e] leading-normal">High-throughput block ingestion and mempool watcher pipelines.</p></div><div><div class="flex items-baseline gap-2"><span class="font-mono text-sm font-bold text-[#710508]">2025</span><span class="font-medium text-sm text-[#142220]">Consensus Engines</span></div><p class="mt-1 text-xs sm:text-[0.8125rem] text-[#5f706e] leading-normal">Raft deterministic state machine replication and gRPC in Go.</p></div><div><div class="flex items-baseline gap-2"><span class="font-mono text-sm font-bold text-[#710508]">2024</span><span class="font-medium text-sm text-[#142220]">Services &amp; APIs</span></div><p class="mt-1 text-xs sm:text-[0.8125rem] text-[#5f706e] leading-normal">Relational schema design, Docker runtimes, and client-side apps.</p></div>`,
    );
  }

  get studiesSafe() {
    return htmlSafe(
      this.portfolioData.site.aboutStudies ||
        `<p class="font-mono text-sm font-bold text-[#710508]">2022 &ndash; 2026</p><p class="text-xs sm:text-[0.8125rem] text-[#475a57]">B.Tech in Computer Science</p>`,
    );
  }

  get focusSafe() {
    return htmlSafe(
      this.portfolioData.site.aboutFocus ||
        `<li class="flex items-center gap-2"><span class="text-[#710508] font-bold">&bull;</span><span>Distributed Systems</span></li><li class="flex items-center gap-2"><span class="text-[#710508] font-bold">&bull;</span><span>Protocol Indexing</span></li><li class="flex items-center gap-2"><span class="text-[#710508] font-bold">&bull;</span><span>Inference Runtimes</span></li><li class="flex items-center gap-2"><span class="text-[#710508] font-bold">&bull;</span><span>Cinematic Frames</span></li>`,
    );
  }

  get portraitSrc(): string {
    return (
      this.portfolioData.site.aboutPortraitSrc || '/visuals/dharanish-about.jpg'
    );
  }

  get tools(): string[] {
    const raw =
      this.portfolioData.site.aboutTools ||
      'Go, Rust, TypeScript, Node.js, PostgreSQL, Docker, Linux, Solidity, Git, Premiere';
    return raw
      .split(',')
      .map((t) => t.trim())
      .filter(Boolean);
  }

  get polaroids() {
    const list = this.portfolioData.frames.filter((f) =>
      Boolean(f.src && f.src.trim() !== ''),
    );

    const fallback = [
      {
        src: '/visuals/festival-lights.jpg',
        alt: 'Festival night canopy',
        caption: 'available light // 35mm',
        doodle: '<3',
        rotation: '-rotate-2',
      },
      {
        src: '/visuals/mccafe-interior.jpg',
        alt: 'McCafé neon and interior geometry',
        caption: 'neon & geometry',
        doodle: 'stills',
        rotation: 'rotate-1',
      },
      {
        src: '/visuals/cumulus-sky.jpg',
        alt: 'Midday cumulus cloud sky',
        caption: 'midday atmosphere',
        doodle: ':)',
        rotation: 'rotate-2',
      },
    ];

    if (list.length >= 3) {
      return [
        {
          src: list[0]!.src,
          alt: list[0]!.alt || list[0]!.caption,
          caption: list[0]!.caption,
          doodle: '<3',
          rotation: '-rotate-2',
        },
        {
          src: list[1]!.src,
          alt: list[1]!.alt || list[1]!.caption,
          caption: list[1]!.caption,
          doodle: 'stills',
          rotation: 'rotate-1',
        },
        {
          src: list[2]!.src,
          alt: list[2]!.alt || list[2]!.caption,
          caption: list[2]!.caption,
          doodle: ':)',
          rotation: 'rotate-2',
        },
      ];
    }

    return fallback;
  }

  <template>
    <SectionShell
      @id="about"
      @index="01"
      @label="About"
      @heading="Curious by nature. Building by practice."
      ...attributes
    >
      {{! Reference Scrapbook / Editorial Sheet Canvas }}
      <div
        data-reveal
        {{reveal}}
        class="editorial-canvas relative overflow-hidden border border-[#142220]/20 bg-[#ece6df] px-7 sm:px-9 lg:px-12 py-6 sm:py-8 lg:py-10 shadow-sm transition-all bg-[linear-gradient(to_right,rgba(20,34,32,0.05)_1px,transparent_1px),linear-gradient(to_bottom,rgba(20,34,32,0.05)_1px,transparent_1px)] bg-[size:22px_22px]"
      >
        {{! Decorative Top Corner Stamp }}
        <div
          class="pointer-events-none absolute top-4 right-4 hidden font-mono text-xs text-[#142220]/40 uppercase tracking-widest sm:block"
        >
          REF // 01-DEV-LENS
        </div>

        {{! Main Grid: Left Portrait + Right Editorial Columns }}
        <div class="grid gap-8 lg:grid-cols-12 lg:gap-10">
          {{! Left Column: Cutout Portrait with Bold Crimson Silhouette Backing }}
          <div class="relative flex flex-col justify-between lg:col-span-4">
            <div class="relative mx-auto w-full max-w-sm lg:max-w-none">
              {{! Stylized Red Paper Cutout Backdrop (2px wider horizontally) }}
              <div
                class="absolute -inset-x-[10px] -inset-y-2 z-0 rounded-[2.5rem] bg-[#710508] transform -rotate-2 opacity-95 transition-transform duration-500 hover:rotate-0"
                aria-hidden="true"
              ></div>

              {{! Portrait Frame with Crimson Paper Cutout Backing }}
              <div
                class="relative z-10 overflow-hidden rounded-[2.25rem] bg-[#ece6df] border-2 border-[#142220]/20 aspect-[4/5]"
              >
                <img
                  src={{this.portraitSrc}}
                  alt="Dharanish A — Software Developer and Cinematographer"
                  class="h-full w-full object-cover object-top transition-transform duration-500 hover:scale-105"
                  loading="lazy"
                  decoding="async"
                />
              </div>

              {{! Masking Tape Sticker Label }}
              <div
                class="absolute -bottom-3 -right-2 z-20 rotate-[-4deg] border border-[#142220]/60 bg-[#ece6df] px-4 py-1.5 font-mono text-xs font-bold uppercase tracking-wider text-[#142220] shadow-[2px_2px_0px_rgba(0,0,0,0.18)]"
              >
                DEV // 35MM
              </div>
            </div>

            {{! Bottom Left Watermark / Signature }}
            <div
              class="mt-6 flex items-baseline justify-between border-t border-[#142220]/15 pt-3"
            >
              <div>
                <p
                  class="font-display text-lg font-bold tracking-tight text-[#142220] leading-tight"
                >
                  dharanish a.
                </p>
                <p
                  class="font-mono text-xs text-[#5f706e] tracking-widest uppercase"
                >
                  backend &bull; visual narrative
                </p>
              </div>
              <div
                class="border border-[#142220]/30 px-3 py-1 font-mono text-xs uppercase text-[#475a57]"
              >
                EST. 2024
              </div>
            </div>
          </div>

          {{! Right Column: Editorial Bio, Timeline & Tech Spec }}
          <div class="flex flex-col justify-between lg:col-span-8">
            <div>
              {{! Header Bar: Hey! I'm Dharanish + Postal Stamps }}
              <div
                class="flex flex-wrap items-center justify-between gap-3 border-b border-[#142220]/15 pb-4"
              >
                <h3
                  class="font-display text-3xl font-bold tracking-tight text-[#142220] sm:text-4xl"
                >
                  {{this.greetingSafe}}
                </h3>
                <div class="flex flex-wrap items-center gap-2">
                  <span
                    class="border border-dashed border-[#142220]/40 bg-white/60 px-3.5 py-1 font-mono text-xs uppercase tracking-wider text-[#475a57]"
                  >
                    [ INDIA // CHENNAI ]
                  </span>
                  <span
                    class="border border-[#710508]/30 bg-[#710508]/10 px-3 py-1 font-mono text-xs uppercase tracking-wider text-[#710508]"
                  >
                    SYSTEMS
                  </span>
                </div>
              </div>

              {{! Three Sub-columns of Details (Story, Experience, Studies/Focus) }}
              <div class="mt-6 grid gap-7 sm:grid-cols-3 lg:gap-8">
                {{! 1. Bio Narrative }}
                <div
                  class="space-y-4 text-sm sm:text-[0.9375rem] leading-relaxed text-[#475a57]"
                >
                  {{this.storySafe}}
                </div>

                {{! 2. Experience Timeline }}
                <div>
                  <h4
                    class="mb-3 flex items-center justify-between font-display text-sm font-bold tracking-wide uppercase text-[#142220]"
                  >
                    <span>Experience</span>
                    <span
                      class="font-mono text-xs text-[#710508]"
                    >Timeline</span>
                  </h4>
                  <div class="space-y-4">
                    {{this.experienceSafe}}
                  </div>
                </div>

                {{! 3. Studies, Focus & Stack }}
                <div class="space-y-5">
                  <div>
                    <h4
                      class="mb-1.5 font-display text-sm font-bold uppercase tracking-wider text-[#142220]"
                    >
                      Studies
                    </h4>
                    {{this.studiesSafe}}
                  </div>

                  <div class="border-t border-[#142220]/10 pt-3">
                    <h4
                      class="mb-1.5 font-display text-sm font-bold uppercase tracking-wider text-[#142220]"
                    >
                      Focus
                    </h4>
                    <ul
                      class="space-y-1.5 text-xs sm:text-[0.8125rem] text-[#475a57]"
                    >
                      {{this.focusSafe}}
                    </ul>
                  </div>

                  <div class="border-t border-[#142220]/10 pt-3">
                    <h4
                      class="mb-2 font-display text-sm font-bold uppercase tracking-wider text-[#142220]"
                    >
                      Toolkit
                    </h4>
                    <div class="flex flex-wrap gap-1.5">
                      {{#each this.tools as |tool|}}
                        <span
                          class="rounded border border-[#142220]/20 bg-white/70 px-2 py-0.5 font-mono text-xs text-[#142220] shadow-[1px_1px_0px_rgba(0,0,0,0.1)]"
                        >
                          {{tool}}
                        </span>
                      {{/each}}
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {{! Bottom Tilted Polaroid Photos Row with Tape Strips & Handwritten Doodles }}
            <div
              class="mt-8 border-t border-[#142220]/15 pt-5 sm:mt-10 sm:pt-6"
            >
              <div
                class="grid grid-cols-1 gap-6 sm:grid-cols-3 sm:gap-4 lg:gap-6"
              >
                {{#each this.polaroids as |polaroid|}}
                  <div
                    class="group relative flex flex-col items-center justify-between rounded-sm border border-[#142220]/25 bg-white p-2.5 pb-3 shadow-[3px_4px_10px_rgba(0,0,0,0.12)] transition-all duration-300 hover:z-30 hover:scale-105 hover:shadow-xl
                      {{polaroid.rotation}}"
                  >
                    {{! Clear Scotch Tape Strip on Top Edge }}
                    <div
                      class="absolute -top-2.5 left-1/2 z-20 h-4 w-12 -translate-x-1/2 transform border border-white/40 bg-white/60 backdrop-blur-xs shadow-xs"
                      aria-hidden="true"
                    ></div>

                    {{! Photo Image Square }}
                    <div
                      class="relative aspect-square w-full overflow-hidden bg-[#142220]/10 border border-[#142220]/10"
                    >
                      <img
                        src={{polaroid.src}}
                        alt={{polaroid.alt}}
                        class="h-full w-full object-cover transition-transform duration-500 group-hover:scale-110"
                        loading="lazy"
                        decoding="async"
                      />
                    </div>

                    {{! Handwritten style caption and doodle }}
                    <div
                      class="mt-2.5 flex w-full items-baseline justify-between px-1"
                    >
                      <span
                        class="truncate font-mono text-xs tracking-tight text-[#475a57]"
                      >
                        {{polaroid.caption}}
                      </span>
                      <span
                        class="font-display text-sm font-bold text-[#710508]/80 group-hover:text-[#710508]"
                      >
                        {{polaroid.doodle}}
                      </span>
                    </div>
                  </div>
                {{/each}}
              </div>
            </div>
          </div>
        </div>
      </div>
    </SectionShell>
  </template>
}
