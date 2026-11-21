import Component from '@glimmer/component';
import { htmlSafe } from '@ember/template';
import type { Aspect, FrameLike } from 'dharanish-portfolio/data/gallery';

const ASPECT: Record<Aspect, string> = {
  wide: 'aspect-[21/9]',
  landscape: 'aspect-[3/2]',
  square: 'aspect-square',
  portrait: 'aspect-[4/5]',
  tall: 'aspect-[2/3]',
};

export interface FrameImageSignature {
  Element: HTMLDivElement;
  Args: {
    frame: FrameLike;
    /** Fill the parent instead of setting an aspect ratio (lightbox). */
    fill?: boolean;
    /** Keep the whole image visible rather than cropping it. */
    contain?: boolean;
    eager?: boolean;
  };
}

/**
 * Renders a real photograph once `frame.src` is set, and a generated
 * placeholder until then. The placeholder is labelled as empty on purpose —
 * nothing here should be mistaken for finished work.
 *
 * There is no next/image equivalent in Ember, so images are plain <img> with
 * lazy loading. Resize and compress before adding them to /public.
 */
export default class FrameImage extends Component<FrameImageSignature> {
  get hasImage(): boolean {
    return Boolean(this.args.frame.src);
  }

  get shape(): string {
    return this.args.fill ? 'h-full w-full' : ASPECT[this.args.frame.aspect];
  }

  get altText(): string {
    return this.args.frame.alt ?? this.args.frame.caption;
  }

  get placeholderLabel(): string {
    return `Empty frame ${this.args.frame.frame} — placeholder for: ${this.args.frame.caption}`;
  }

  get gradient() {
    const h = this.args.frame.hue;
    return htmlSafe(
      `background: linear-gradient(${140 + (h % 70)}deg, hsl(${h} 16% 10%) 0%, hsl(${h} 10% 6%) 52%, #080808 100%)`,
    );
  }

  <template>
    {{#if this.hasImage}}
      <div
        class="bg-surface relative overflow-hidden {{this.shape}}"
        ...attributes
      >
        <img
          src={{@frame.src}}
          alt={{this.altText}}
          loading={{if @eager "eager" "lazy"}}
          decoding="async"
          class="absolute inset-0 h-full w-full
            {{if @contain 'object-contain' 'object-cover'}}"
        />
      </div>
    {{else}}
      <div
        role="img"
        aria-label={{this.placeholderLabel}}
        class="relative overflow-hidden ring-1 ring-[rgba(242,240,235,0.08)] ring-inset
          {{this.shape}}"
        style={{this.gradient}}
        ...attributes
      >
        <div aria-hidden="true" class="frame-dots absolute inset-0 opacity-70">
        </div>
        <div
          aria-hidden="true"
          class="absolute inset-0 flex items-center justify-center"
        >
          <span
            class="text-meta text-bone/22 font-mono tracking-[0.22em] uppercase"
          >
            {{@frame.frame}}
            / empty
          </span>
        </div>
      </div>
    {{/if}}
  </template>
}
