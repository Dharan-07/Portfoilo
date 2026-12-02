import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';
import type { Familiarity } from 'dharanish-portfolio/data/interests';

export interface EngineeringSignature {
  Element: HTMLElement;
}

/**
 * Underlined means hands-on; plain means still reading into it. The legend at
 * the top carries that rule once, so no row needs a repeated label.
 */
const WORKED = 'text-bone border-b border-[rgba(100,140,255,0.45)] pb-0.5';
const EXPLORING = 'text-smoke';

type Filter = 'all' | Familiarity;

export default class Engineering extends Component<EngineeringSignature> {
  @service declare portfolioData: PortfolioDataService;
  @tracked activeFilter: Filter = 'all';

  @action
  toggleFilter(filter: Familiarity) {
    if (this.activeFilter === filter) {
      this.activeFilter = 'all';
    } else {
      this.activeFilter = filter;
    }
  }

  @action
  resetFilter() {
    this.activeFilter = 'all';
  }

  get filteredGroups() {
    return this.portfolioData.interests.map((group) => {
      const items =
        this.activeFilter === 'all'
          ? group.items
          : group.items.filter((i) => i.familiarity === this.activeFilter);
      return {
        ...group,
        items,
      };
    });
  }

  get heading(): string {
    return this.portfolioData.site.engineeringHeading || 'Things I explore.';
  }

  get lede(): string {
    return (
      this.portfolioData.site.engineeringLede ||
      'A map of where my attention goes, not a claim to have finished any of it.'
    );
  }

  get labelFilter(): string {
    return this.portfolioData.site.engineeringLabelFilter || 'Filter list';
  }

  get labelWorked(): string {
    return this.portfolioData.site.engineeringLabelWorked || 'built with this';
  }

  get labelExploring(): string {
    return (
      this.portfolioData.site.engineeringLabelExploring || 'currently learning'
    );
  }

  <template>
    <SectionShell
      @id="engineering"
      @index="02"
      @label="Interests"
      @heading={{this.heading}}
      @lede={{this.lede}}
      ...attributes
    >
      {{! Interactive Filter / Legend Controls }}
      <div
        data-reveal
        {{reveal}}
        class="mb-16 flex flex-wrap items-center gap-x-8 gap-y-3"
      >
        <span class="meta">{{this.labelFilter}}</span>
        <div
          role="group"
          aria-label="Filter skills by familiarity"
          class="flex flex-wrap items-center gap-x-4 gap-y-2"
        >
          <button
            type="button"
            aria-pressed={{if (eq this.activeFilter "all") "true" "false"}}
            class="cursor-pointer text-micro uppercase tracking-wider transition-all px-2.5 py-1 rounded
              {{if
                (eq this.activeFilter 'all')
                'bg-bone/15 text-bone font-bold'
                'text-smoke hover:text-bone'
              }}"
            {{on "click" this.resetFilter}}
          >
            all
          </button>

          <button
            type="button"
            aria-pressed={{if (eq this.activeFilter "worked") "true" "false"}}
            class="cursor-pointer text-micro transition-all px-2.5 py-1 rounded
              {{if
                (eq this.activeFilter 'worked')
                'bg-[rgba(100,140,255,0.2)] text-bone font-bold border-b-2 border-[rgba(100,140,255,0.85)]'
                'text-bone/80 border-b border-[rgba(100,140,255,0.45)] hover:text-bone hover:border-[rgba(100,140,255,0.85)]'
              }}"
            {{on "click" (fn this.toggleFilter "worked")}}
          >
            {{this.labelWorked}}
          </button>

          <button
            type="button"
            aria-pressed={{if
              (eq this.activeFilter "exploring")
              "true"
              "false"
            }}
            class="cursor-pointer text-micro transition-all px-2.5 py-1 rounded
              {{if
                (eq this.activeFilter 'exploring')
                'bg-bone/15 text-bone font-bold'
                'text-smoke hover:text-bone'
              }}"
            {{on "click" (fn this.toggleFilter "exploring")}}
          >
            {{this.labelExploring}}
          </button>
        </div>
      </div>

      <div class="flex flex-col">
        {{#each this.filteredGroups as |group|}}
          <div
            data-reveal
            {{reveal}}
            class="hairline-t grid gap-x-14 gap-y-6 py-10 first:border-t-0 first:pt-0 lg:grid-cols-12"
          >
            <div class="lg:col-span-4">
              <h3
                class="font-display text-title text-bone font-medium tracking-[-0.02em]"
              >
                {{group.title}}
              </h3>
              <p
                class="text-micro text-smoke mt-3 max-w-[38ch]"
              >{{group.note}}</p>
            </div>

            <ul
              {{! content-start matters: this ul is a direct grid child, so it
                  stretches to the row height set by the taller left column,
                  and the default align-content then spreads the wrapped lines
                  across the full 150px height. }}
              class="flex flex-wrap content-start items-baseline gap-x-8 gap-y-4 lg:col-span-8"
            >
              {{#each group.items as |item|}}
                <li
                  class="font-display text-base tracking-[-0.01em] transition-colors
                    {{if (eq item.familiarity 'worked') WORKED EXPLORING}}"
                >
                  {{item.name}}
                </li>
              {{else}}
                <li class="text-micro text-smoke/50 italic">
                  None currently in this category.
                </li>
              {{/each}}
            </ul>
          </div>
        {{/each}}
      </div>
    </SectionShell>
  </template>
}
