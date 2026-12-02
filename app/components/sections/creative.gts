import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';
import { service } from '@ember/service';
import SectionShell from 'dharanish-portfolio/components/section-shell';
import FrameImage from 'dharanish-portfolio/components/frame-image';
import {
  IconArrowLeft,
  IconArrowRight,
  IconX,
} from 'dharanish-portfolio/components/icons';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import onInsert from 'dharanish-portfolio/modifiers/on-insert';
import {
  galleryCategories,
  type Aspect,
  type Frame,
  type GalleryCategory,
} from 'dharanish-portfolio/data/gallery';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';

/** Footprints vary per aspect so the grid never settles into a tidy rhythm. */
const SPAN: Record<Aspect, string> = {
  wide: 'col-span-2 lg:col-span-7',
  landscape: 'col-span-2 lg:col-span-5',
  square: 'col-span-1 lg:col-span-4',
  portrait: 'col-span-1 lg:col-span-4',
  tall: 'col-span-1 lg:col-span-3',
};

type Filter = GalleryCategory | 'All';

type Tile = {
  id: string;
  frame: Frame;
  index: number;
  span: string;
  label: string;
};

export interface CreativeSignature {
  Element: HTMLElement;
}

export default class Creative extends Component<CreativeSignature> {
  @service declare portfolioData: PortfolioDataService;
  @tracked filter: Filter = 'All';
  @tracked openIndex: number | null = null;

  filters: Filter[] = ['All', ...galleryCategories];

  #dialog?: HTMLDialogElement;

  get visible(): Tile[] {
    const list: Frame[] =
      this.filter === 'All'
        ? this.portfolioData.frames
        : this.portfolioData.frames.filter((f) => f.category === this.filter);

    return list.map((frame, index) => ({
      id: frame.id,
      frame,
      index,
      span: SPAN[frame.aspect],
      label: `Open frame ${frame.frame} — ${frame.caption}`,
    }));
  }

  get current(): Frame | null {
    if (this.openIndex === null) return null;
    return this.visible[this.openIndex]?.frame ?? null;
  }

  get counter(): string {
    if (this.openIndex === null) return '';
    const of = String(this.visible.length).padStart(2, '0');
    return `${String(this.openIndex + 1).padStart(2, '0')} / ${of}`;
  }

  get frameCountLabel(): string {
    const n = this.visible.length;
    return `${n} ${n === 1 ? 'frame' : 'frames'}`;
  }

  @action
  registerDialog(element: HTMLElement) {
    this.#dialog = element as HTMLDialogElement;
  }

  @action
  setFilter(filter: Filter) {
    this.filter = filter;
    this.close();
  }

  @action
  open(index: number) {
    this.openIndex = index;
    // showModal gives focus trapping, Escape and inertness from the platform.
    this.#dialog?.showModal();
    document.body.style.overflow = 'hidden';
  }

  @action
  close() {
    if (this.#dialog?.open) this.#dialog.close();
  }

  @action
  onDialogClose() {
    this.openIndex = null;
    document.body.style.overflow = '';
  }

  @action
  step(delta: number) {
    if (this.openIndex === null) return;
    const length = this.visible.length;
    this.openIndex = (this.openIndex + delta + length) % length;
  }

  @action
  onDialogKeydown(event: KeyboardEvent) {
    if (event.key === 'ArrowRight') this.step(1);
    if (event.key === 'ArrowLeft') this.step(-1);
  }

  /** Clicking the backdrop closes; native dialog does not do this for us. */
  @action
  onDialogClick(event: MouseEvent) {
    if (event.target === this.#dialog) this.close();
  }

  <template>
    <SectionShell
      @id="visuals"
      @index="04"
      @label="Visuals"
      @cinematic={{true}}
      @heading="Beyond the screen."
      @lede="Not everything is code. Some things are better captured through a lens."
      ...attributes
    >
      <div
        data-reveal
        {{reveal}}
        class="mb-10 flex flex-wrap items-center justify-between gap-x-10 gap-y-5"
      >
        <div
          role="group"
          aria-label="Filter frames by category"
          class="flex flex-wrap items-center gap-x-6 gap-y-3"
        >
          {{#each this.filters as |option|}}
            <button
              type="button"
              aria-pressed={{if (eq this.filter option) "true" "false"}}
              class="text-micro cursor-pointer pb-1 transition-colors duration-300
                {{if
                  (eq this.filter option)
                  'text-bone border-b border-[rgba(100,140,255,0.6)]'
                  'text-smoke hover:text-ash border-b border-transparent'
                }}"
              {{on "click" (fn this.setFilter option)}}
            >
              {{option}}
            </button>
          {{/each}}
        </div>

        <p class="meta">{{this.frameCountLabel}}</p>
      </div>

      <div data-reveal {{reveal}} class="mb-12">
        <p class="text-micro text-smoke max-w-[62ch]">
          A curated selection of 35mm and medium format frames, cinematography
          stills, and visual experiments exploring ambient light, geometry, and
          atmosphere.
        </p>
      </div>

      {{#if this.visible.length}}
        <ul
          class="grid grid-cols-2 gap-2.5 [grid-auto-flow:dense] lg:grid-cols-12"
        >
          {{#each this.visible key="id" as |tile|}}
            <li class={{tile.span}}>
              <button
                type="button"
                aria-label={{tile.label}}
                class="group focus-visible:outline-signal relative block w-full cursor-pointer overflow-hidden text-left focus-visible:outline-2 focus-visible:outline-offset-2"
                {{on "click" (fn this.open tile.index)}}
              >
                <FrameImage
                  @frame={{tile.frame}}
                  class="transition-transform duration-[900ms] ease-[cubic-bezier(0.16,1,0.3,1)] group-hover:scale-[1.025]"
                />

                <span
                  aria-hidden="true"
                  class="pointer-events-none absolute inset-0 bg-gradient-to-t from-[rgba(5,5,5,0.85)] via-transparent to-transparent opacity-0 transition-opacity duration-500 group-hover:opacity-100"
                ></span>
                <span
                  class="pointer-events-none absolute inset-x-0 bottom-0 flex items-end justify-between gap-3 p-3 opacity-0 transition-opacity duration-500 group-hover:opacity-100 md:p-4"
                >
                  <span
                    class="text-meta text-bone/85 max-w-[22ch] font-mono leading-snug"
                  >
                    {{tile.frame.caption}}
                  </span>
                  <span class="text-meta text-signal font-mono tabular-nums">
                    {{tile.frame.frame}}
                  </span>
                </span>
              </button>
            </li>
          {{/each}}
        </ul>
      {{else}}
        <div
          class="border border-dashed border-[#142220]/20 bg-white/40 p-12 text-center"
        >
          <p class="font-mono text-xs uppercase tracking-wider text-[#5f706e]">
            No photographs available in this category yet.
          </p>
        </div>
      {{/if}}

      {{! A <dialog> is interactive by definition — close/keydown/click are the
          platform's own events for it — but the rule does not know the tag. }}
      {{! template-lint-disable no-invalid-interactive }}
      <dialog
        class="lightbox"
        aria-label="Frame viewer"
        {{onInsert this.registerDialog}}
        {{on "close" this.onDialogClose}}
        {{on "keydown" this.onDialogKeydown}}
        {{on "click" this.onDialogClick}}
      >
        {{#if this.current}}
          <div class="flex h-full w-full flex-col">
            <div
              class="flex shrink-0 items-center justify-between gap-6 px-5 py-4 md:px-8"
            >
              <p class="meta tabular-nums">{{this.counter}}</p>
              <button
                type="button"
                aria-label="Close frame"
                class="text-ash hover:text-bone -mr-2 cursor-pointer p-2 transition-colors duration-300"
                {{on "click" this.close}}
              >
                <IconX class="size-5" />
              </button>
            </div>

            <div
              class="flex min-h-0 flex-1 items-center justify-center px-5 pb-2 md:px-16"
            >
              <FrameImage
                @frame={{this.current}}
                @fill={{true}}
                @contain={{true}}
                @eager={{true}}
                class="max-h-full"
              />
            </div>

            <div
              class="flex shrink-0 flex-wrap items-center justify-between gap-x-8 gap-y-4 px-5 py-5 md:px-8 md:py-7"
            >
              <div class="min-w-0">
                <p
                  class="font-editorial text-bone text-[1.25rem] italic md:text-[1.5rem]"
                >
                  {{this.current.caption}}
                </p>
                <p class="meta mt-2">{{this.current.category}}</p>
              </div>

              <div class="flex items-center gap-2">
                <button
                  type="button"
                  aria-label="Previous frame"
                  class="text-ash hover:text-bone hover:border-hairline-strong cursor-pointer border border-[rgba(242,240,235,0.12)] p-3 transition-colors duration-300"
                  {{on "click" (fn this.step -1)}}
                >
                  <IconArrowLeft class="size-4" />
                </button>
                <button
                  type="button"
                  aria-label="Next frame"
                  class="text-ash hover:text-bone hover:border-hairline-strong cursor-pointer border border-[rgba(242,240,235,0.12)] p-3 transition-colors duration-300"
                  {{on "click" (fn this.step 1)}}
                >
                  <IconArrowRight class="size-4" />
                </button>
              </div>
            </div>
          </div>
        {{/if}}
      </dialog>
      {{! template-lint-enable no-invalid-interactive }}
    </SectionShell>
  </template>
}
