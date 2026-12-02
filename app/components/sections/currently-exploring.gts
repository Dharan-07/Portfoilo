import Component from '@glimmer/component';
import { service } from '@ember/service';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import type { Entry } from 'dharanish-portfolio/data/exploring';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';

export interface CurrentlyExploringSignature {
  Element: HTMLElement;
}

export default class CurrentlyExploring extends Component<CurrentlyExploringSignature> {
  @service declare portfolioData: PortfolioDataService;

  get exploring(): Entry[] {
    return this.portfolioData.exploring;
  }

  <template>
    <SectionShell
      @id="exploring"
      @index="05"
      @label="Current"
      @heading="Always in progress."
      @lede="What I am reading into right now. It changes, which is rather the point."
      ...attributes
    >
      <dl class="flex flex-col">
        {{#each this.exploring as |entry|}}
          <div
            data-reveal
            {{reveal}}
            class="hairline-t grid gap-x-14 gap-y-3 py-8 first:border-t-0 first:pt-0 lg:grid-cols-12"
          >
            <dt
              class="font-display text-bone text-[1.0625rem] font-medium tracking-[-0.01em] lg:col-span-4"
            >
              {{entry.topic}}
            </dt>
            <dd
              class="text-micro text-ash max-w-[56ch] lg:col-span-7 lg:col-start-6"
            >
              {{entry.note}}
            </dd>
          </div>
        {{/each}}
      </dl>
    </SectionShell>
  </template>
}
