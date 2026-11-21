import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { guidFor } from '@ember/object/internals';
import { IconMinus, IconPlus } from 'dharanish-portfolio/components/icons';

export interface CaseStudySignature {
  Element: HTMLDivElement;
  Args: {
    paragraphs: string[];
    /** Named so the control reads clearly when several are on the page. */
    projectTitle: string;
  };
}

/**
 * Framer Motion's animated height is replaced by a CSS grid-template-rows
 * 0fr -> 1fr transition, which animates to the content's natural height
 * without measuring it in JS.
 */
export default class CaseStudy extends Component<CaseStudySignature> {
  @tracked open = false;

  panelId = `case-study-${guidFor(this)}`;

  @action
  toggle() {
    this.open = !this.open;
  }

  <template>
    <div ...attributes>
      <button
        type="button"
        aria-expanded={{if this.open "true" "false"}}
        aria-controls={{this.panelId}}
        class="text-ash hover:text-bone group inline-flex cursor-pointer items-center gap-2.5 transition-colors duration-300"
        {{on "click" this.toggle}}
      >
        {{#if this.open}}
          <IconMinus class="size-3.5" />
        {{else}}
          <IconPlus class="size-3.5" />
        {{/if}}
        <span class="meta group-hover:text-bone transition-colors duration-300">
          {{if this.open "Close" "Case study"}}
          <span class="sr-only">for {{@projectTitle}}</span>
        </span>
      </button>

      <div
        id={{this.panelId}}
        class="disclosure"
        data-open={{if this.open "true" "false"}}
      >
        <div>
          <div class="max-w-[62ch] space-y-5 pt-7">
            {{#each @paragraphs as |paragraph|}}
              <p class="text-micro text-ash leading-[1.75]">{{paragraph}}</p>
            {{/each}}
          </div>
        </div>
      </div>
    </div>
  </template>
}
