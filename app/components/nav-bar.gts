import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { service } from '@ember/service';
import { eq } from 'ember-truth-helpers';
import {
  IconMenu,
  IconX,
  IconSparkle,
} from 'dharanish-portfolio/components/icons';
import onInsert from 'dharanish-portfolio/modifiers/on-insert';
import { navSections, sections } from 'dharanish-portfolio/data/site';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';

export interface NavBarSignature {
  Element: HTMLElement;
}

export default class NavBar extends Component<NavBarSignature> {
  @service declare portfolioData: PortfolioDataService;
  @tracked scrolled = false;
  @tracked activeId = '';
  @tracked menuOpen = false;

  navSections = navSections;

  get site() {
    return this.portfolioData.site;
  }

  get brand(): string {
    return this.site.shortName.toUpperCase();
  }

  /** Window listeners, torn down by the modifier that installs them. */
  @action
  setup() {
    let frame = 0;

    const update = () => {
      frame = 0;
      this.scrolled = window.scrollY > 24;

      // Active section = whichever crosses a line 30% down the viewport.
      // Deliberately positional rather than an IntersectionObserver ratio:
      // a section taller than about three viewports never reaches a usable
      // ratio, so Projects and Visuals would never light up.
      const probe = window.innerHeight * 0.3;
      let active = '';
      for (const section of sections) {
        const element = document.getElementById(section.id);
        if (!element) continue;
        const rect = element.getBoundingClientRect();
        if (rect.top <= probe && rect.bottom > probe) {
          active = section.id;
          break;
        }
      }
      this.activeId = active;
    };

    const onScroll = () => {
      frame ||= requestAnimationFrame(update);
    };
    const onKeydown = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && this.menuOpen) this.setMenu(false);
    };

    update();
    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll, { passive: true });
    window.addEventListener('keydown', onKeydown);

    return () => {
      if (frame) cancelAnimationFrame(frame);
      window.removeEventListener('scroll', onScroll);
      window.removeEventListener('resize', onScroll);
      window.removeEventListener('keydown', onKeydown);
      document.body.style.overflow = '';
    };
  }

  #menuTrigger?: HTMLElement;

  @action
  registerTrigger(element: HTMLElement) {
    this.#menuTrigger = element;
  }

  /** Moving focus into the overlay, and back out, is done here rather than
   *  with an autofocus attribute so focus returns where it came from. */
  @action
  focusOnOpen(element: HTMLElement) {
    element.focus();
  }

  @action
  setMenu(open: boolean) {
    this.menuOpen = open;
    // Lock the page behind the mobile overlay.
    document.body.style.overflow = open ? 'hidden' : '';
    if (!open) this.#menuTrigger?.focus();
  }

  <template>
    <header
      class="fixed inset-x-0 top-0 z-60 border-b border-cream/15 bg-header text-cream shadow-md shadow-black/25 transition-all duration-500
        {{if this.scrolled 'bg-header/95 backdrop-blur-xl' 'bg-header'}}"
      {{onInsert this.setup}}
      ...attributes
    >
      <div class="shell flex h-16 items-center justify-between gap-6 md:h-20">
        <a href="#top" class="group flex items-center gap-2 whitespace-nowrap">
          <IconSparkle class="size-4.5 text-[#e5a93b]" />
          <span
            class="font-editorial text-xl font-normal tracking-wide text-cream transition-colors duration-300 group-hover:text-[#e5a93b]"
          >
            {{this.site.name}}
          </span>
        </a>

        <nav aria-label="Sections" class="hidden items-center md:flex">
          <ul class="flex items-center gap-8">
            {{#each this.navSections as |item|}}
              <li>
                <a
                  href="#{{item.id}}"
                  aria-current={{if (eq this.activeId item.id) "true" "false"}}
                  class="text-micro relative py-1 transition-colors duration-300
                    {{if
                      (eq this.activeId item.id)
                      'text-cream font-medium'
                      'text-cream/75 hover:text-cream'
                    }}"
                >
                  {{item.nav}}
                  {{#if (eq this.activeId item.id)}}
                    <span
                      aria-hidden="true"
                      class="bg-cream absolute -bottom-0.5 left-0 h-px w-full"
                    ></span>
                  {{/if}}
                </a>
              </li>
            {{/each}}
          </ul>

          <a
            href="#contact"
            class="ml-6 rounded-full bg-[#e5a93b] px-4 py-1.5 font-mono text-xs font-semibold text-[#142220] shadow-sm transition-all duration-300 hover:scale-105 hover:bg-[#f5dabf]"
          >
            Get in touch!
          </a>
        </nav>

        <button
          type="button"
          aria-label="Open menu"
          aria-expanded={{if this.menuOpen "true" "false"}}
          class="text-cream/80 hover:text-cream -mr-2 cursor-pointer p-2 transition-colors md:hidden"
          {{onInsert this.registerTrigger}}
          {{on "click" (fn this.setMenu true)}}
        >
          <IconMenu class="size-5" />
        </button>
      </div>
    </header>

    {{#if this.menuOpen}}
      <div
        role="dialog"
        aria-modal="true"
        aria-label="Menu"
        class="bg-header text-cream fixed inset-0 z-80 md:hidden"
      >
        <div class="shell flex h-16 items-center justify-between">
          <span class="font-display text-micro text-cream/80 tracking-[0.1em]">
            {{this.site.initial}}
            /
            {{this.brand}}
          </span>
          <button
            type="button"
            aria-label="Close menu"
            class="text-cream/80 hover:text-cream -mr-2 cursor-pointer p-2 transition-colors"
            {{onInsert this.focusOnOpen}}
            {{on "click" (fn this.setMenu false)}}
          >
            <IconX class="size-5" />
          </button>
        </div>

        <nav aria-label="Menu sections" class="shell mt-16">
          <ul class="flex flex-col">
            {{#each this.navSections as |item|}}
              <li class="border-b border-cream/15">
                <a
                  href="#{{item.id}}"
                  class="font-display text-cream block py-5 text-[1.75rem] tracking-[-0.02em]"
                  {{on "click" (fn this.setMenu false)}}
                >
                  {{item.nav}}
                </a>
              </li>
            {{/each}}
          </ul>

          <p class="meta mt-12 flex items-center gap-2">
            <span class="bg-signal inline-flex size-1.5 rounded-full"></span>
            <span class="text-ash normal-case">{{this.site.availability}}</span>
          </p>
        </nav>
      </div>
    {{/if}}
  </template>
}
