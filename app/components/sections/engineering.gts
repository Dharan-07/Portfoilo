import type { TOC } from '@ember/component/template-only';
import { eq } from 'ember-truth-helpers';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import { interestGroups } from 'dharanish-portfolio/data/interests';

export interface EngineeringSignature {
  Element: HTMLElement;
}

/**
 * Underlined means hands-on; plain means still reading into it. The legend at
 * the top carries that rule once, so no row needs a repeated label.
 */
const WORKED = 'text-bone border-b border-[rgba(100,140,255,0.45)] pb-0.5';
const EXPLORING = 'text-smoke';

const Engineering: TOC<EngineeringSignature> = <template>
  <SectionShell
    @id="engineering"
    @index="02"
    @label="Interests"
    @heading="Things I explore."
    @lede="A map of where my attention goes, not a claim to have finished any of it."
    ...attributes
  >
    <div
      data-reveal
      {{reveal}}
      class="mb-16 flex flex-wrap items-center gap-x-8 gap-y-3"
    >
      <span class="meta">Reading the list</span>
      <span class="flex flex-wrap items-center gap-x-7 gap-y-3">
        <span class="text-micro {{WORKED}}">built with this</span>
        <span class="text-micro {{EXPLORING}}">currently learning</span>
      </span>
    </div>

    <div class="flex flex-col">
      {{#each interestGroups as |group|}}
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
                across that height instead of honouring gap-y. }}
            class="flex flex-wrap content-start items-start gap-x-7 gap-y-4 lg:col-span-7 lg:col-start-6 lg:pt-1.5"
          >
            {{#each group.items as |item|}}
              <li
                class="text-micro
                  {{if (eq item.familiarity 'worked') WORKED EXPLORING}}"
              >
                {{item.name}}
              </li>
            {{/each}}
          </ul>
        </div>
      {{/each}}
    </div>
  </SectionShell>
</template>;

export default Engineering;
