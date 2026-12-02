import type { TOC } from '@ember/component/template-only';
import reveal from 'dharanish-portfolio/modifiers/reveal';

export interface SectionShellSignature {
  Element: HTMLElement;
  Args: {
    id: string;
    /** Plate number in the margin — the page reads as an ordered document. */
    index: string;
    label: string;
    heading: string;
    /** Sits under the heading, at reading width. */
    lede?: string;
    /** Creative sections switch to the editorial serif register. */
    cinematic?: boolean;
  };
  Blocks: { default: [] };
}

const SectionShell: TOC<SectionShellSignature> = <template>
  <section
    id={{@id}}
    aria-labelledby="{{@id}}-heading"
    class="hairline-t relative z-10 scroll-mt-24 py-24 md:py-36"
    ...attributes
  >
    <div class="shell">
      <div class="margins">
        <div class="lg:sticky lg:top-28 lg:self-start">
          <p class="meta flex items-baseline gap-3 lg:flex-col lg:gap-2">
            <span class="text-bone/40 tabular-nums">{{@index}}</span>
            <span>{{@label}}</span>
          </p>
        </div>

        <div class="min-w-0">
          <div data-reveal {{reveal}}>
            <h2
              id="{{@id}}-heading"
              class="text-section text-bone max-w-[22ch]
                {{if
                  @cinematic
                  'font-editorial tracking-[-0.01em] italic'
                  'font-display font-medium tracking-[-0.025em]'
                }}"
            >
              {{@heading}}
            </h2>

            {{#if @lede}}
              <p
                class="text-lede text-ash mt-6 max-w-[58ch]
                  {{if @cinematic 'font-editorial italic' ''}}"
              >
                {{@lede}}
              </p>
            {{/if}}
          </div>

          <div class="mt-14 md:mt-20">{{yield}}</div>
        </div>
      </div>
    </div>
  </section>
</template>;

export default SectionShell;
