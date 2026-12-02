import Component from '@glimmer/component';
import { service } from '@ember/service';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import FrameImage from 'dharanish-portfolio/components/frame-image';
import StatusBadge from 'dharanish-portfolio/components/status-badge';
import CaseStudy from 'dharanish-portfolio/components/case-study';
import { IconArrowUpRight } from 'dharanish-portfolio/components/icons';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';
import type { FrameLike } from 'dharanish-portfolio/data/gallery';

export interface ProjectsSignature {
  Element: HTMLElement;
}

export default class Projects extends Component<ProjectsSignature> {
  @service declare portfolioData: PortfolioDataService;

  get featured() {
    return this.portfolioData.featuredProject;
  }

  get catalogue() {
    return this.portfolioData.catalogueProjects;
  }

  /** The featured still, drawn by the same component as the gallery frames. */
  get featuredFrame(): FrameLike {
    return {
      frame: this.featured.plate,
      caption: this.featured.title,
      aspect: 'wide',
      src: this.featured.image,
      alt: this.featured.image ? `${this.featured.title} interface` : undefined,
      hue: this.featured.hue,
    };
  }

  <template>
    <SectionShell
      @id="projects"
      @index="03"
      @label="Work"
      @heading="Things I've built."
      @lede="Six projects, each started to answer a question I could not answer by reading. Catalogued newest first."
      ...attributes
    >
      {{! Featured work gets a layout of its own rather than another card. }}
      <article class="mb-24 md:mb-32">
        <div data-reveal {{reveal}}>
          <FrameImage @frame={{this.featuredFrame}} @eager={{true}} />
        </div>

        <div class="mt-10 grid gap-x-14 gap-y-9 lg:grid-cols-12">
          <div class="lg:col-span-7">
            <div
              data-reveal
              {{reveal}}
              class="flex flex-wrap items-center gap-x-6 gap-y-2"
            >
              <span class="meta text-steel tabular-nums">
                {{this.featured.plate}}
              </span>
              <StatusBadge @status={{this.featured.status}} />
              <span class="meta tabular-nums">{{this.featured.year}}</span>
            </div>

            <div data-reveal {{reveal delay=50}}>
              <h3
                class="font-display text-bone mt-5 text-[clamp(1.875rem,3vw+1rem,3.25rem)] leading-[1.04] font-medium tracking-[-0.03em]"
              >
                {{this.featured.title}}
              </h3>
              <p class="text-lede text-ash mt-5 max-w-[52ch]">
                {{this.featured.summary}}
              </p>
            </div>

            <div data-reveal {{reveal delay=100}} class="mt-9">
              <CaseStudy
                @paragraphs={{this.featured.caseStudy}}
                @projectTitle={{this.featured.title}}
              />
            </div>
          </div>

          <div
            data-reveal
            {{reveal delay=120}}
            class="lg:col-span-4 lg:col-start-9"
          >
            <p class="meta mb-4">Stack</p>
            <ul class="flex flex-wrap gap-x-4 gap-y-2">
              {{#each this.featured.stack as |tech|}}
                <li class="text-meta text-smoke font-mono">{{tech}}</li>
              {{/each}}
            </ul>
            {{#if this.featured.repo}}
              <div class="mt-7">
                <a
                  href={{this.featured.repo}}
                  target="_blank"
                  rel="noreferrer noopener"
                  class="text-micro text-ash hover:text-bone group inline-flex items-center gap-1.5 transition-colors duration-300"
                >
                  Source
                  <IconArrowUpRight
                    class="group-hover:text-signal size-3.5 transition-colors duration-300"
                  />
                  <span class="sr-only">
                    for
                    {{this.featured.title}}
                    on GitHub</span>
                </a>
              </div>
            {{/if}}
          </div>
        </div>
      </article>

      <ol class="flex flex-col">
        {{#each this.catalogue as |project|}}
          <li data-reveal {{reveal}} class="hairline-t group py-10 md:py-12">
            <div class="grid gap-x-10 gap-y-6 lg:grid-cols-12">
              <span
                class="meta text-steel group-hover:text-signal tabular-nums transition-colors duration-500 lg:col-span-1"
              >
                {{project.plate}}
              </span>

              <div class="lg:col-span-5 lg:col-start-2">
                <h3
                  class="font-display text-title text-bone font-medium tracking-[-0.025em]"
                >
                  {{project.title}}
                </h3>
                <p class="text-base text-ash mt-3.5 max-w-[50ch]">
                  {{project.summary}}
                </p>
                <div class="mt-7">
                  <CaseStudy
                    @paragraphs={{project.caseStudy}}
                    @projectTitle={{project.title}}
                  />
                </div>
              </div>

              <div class="lg:col-span-3 lg:col-start-8 lg:pt-2">
                <ul class="flex flex-wrap gap-x-4 gap-y-2">
                  {{#each project.stack as |tech|}}
                    <li class="text-meta text-smoke font-mono">{{tech}}</li>
                  {{/each}}
                </ul>
              </div>

              <div
                class="flex flex-wrap items-baseline gap-x-6 gap-y-2 lg:col-span-2 lg:col-start-11 lg:flex-col lg:items-end lg:pt-1.5"
              >
                <StatusBadge @status={{project.status}} />
                <span class="meta tabular-nums">{{project.year}}</span>
                {{#if project.repo}}
                  <a
                    href={{project.repo}}
                    target="_blank"
                    rel="noreferrer noopener"
                    class="text-micro text-ash hover:text-bone group inline-flex items-center gap-1.5 transition-colors duration-300"
                  >
                    Source
                    <IconArrowUpRight
                      class="group-hover:text-signal size-3.5 transition-colors duration-300"
                    />
                    <span class="sr-only">
                      for
                      {{project.title}}
                      on GitHub</span>
                  </a>
                {{/if}}
              </div>
            </div>
          </li>
        {{/each}}
      </ol>
    </SectionShell>
  </template>
}
