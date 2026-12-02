import Component from '@glimmer/component';
import { service } from '@ember/service';
import AsciiScene from 'dharanish-portfolio/components/ascii-scene';
import { IconArrowUpRight } from 'dharanish-portfolio/components/icons';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import type PortfolioDataService from 'dharanish-portfolio/services/portfolio-data';

type Channel = {
  label: string;
  value: string;
  href: string;
  external: boolean;
};

export interface ContactSignature {
  Element: HTMLElement;
}

/**
 * Given a bespoke layout rather than SectionShell — it is the closing
 * statement, so the heading is set much larger and in the serif register to
 * bookend the hero's second line.
 */
export default class Contact extends Component<ContactSignature> {
  @service declare portfolioData: PortfolioDataService;

  get contactHeading(): string {
    return (
      this.portfolioData.site.contactHeading ||
      'Have something interesting to build?'
    );
  }

  get contactNote(): string {
    return (
      this.portfolioData.site.contactNote ||
      'I am looking for backend and systems work, and I am always glad to talk about a hard problem — or about cameras.'
    );
  }

  /** Email only appears once email is configured. */
  get channels(): Channel[] {
    const s = this.portfolioData.site;
    const channels: Channel[] = [];

    if (s.email) {
      channels.push({
        label: 'Email',
        value: s.email,
        href: `mailto:${s.email}`,
        external: false,
      });
    }

    channels.push(
      {
        label: 'GitHub',
        value: s.githubHandle || 'Dharan-07',
        href: s.github || 'https://github.com/Dharan-07',
        external: true,
      },
      {
        label: 'LinkedIn',
        value: s.linkedinHandle || '0702dharanish',
        href: s.linkedin || 'https://linkedin.com/in/0702dharanish',
        external: true,
      },
    );

    if (s.resumeUrl) {
      channels.push({
        label: 'Resume',
        value: 'CV [PDF]',
        href: s.resumeUrl,
        external: true,
      });
    }

    return channels;
  }

  <template>
    <section
      id="contact"
      aria-labelledby="contact-heading"
      class="hairline-t relative z-10 scroll-mt-24 py-28 md:py-40"
      ...attributes
    >
      <div class="shell">
        <div class="margins">
          <div class="lg:sticky lg:top-28 lg:self-start">
            <p class="meta flex items-baseline gap-3 lg:flex-col lg:gap-2">
              <span class="text-bone/40 tabular-nums">06</span>
              <span>Contact</span>
            </p>
          </div>

          <div class="min-w-0">
            <div class="grid gap-10 lg:grid-cols-12 lg:items-center">
              <div class="lg:col-span-8">
                <div data-reveal {{reveal}}>
                  <h2
                    id="contact-heading"
                    class="font-editorial text-bone max-w-[20ch] text-[clamp(2.25rem,6vw+0.5rem,5.5rem)] leading-[0.98] tracking-[-0.015em] italic"
                  >
                    {{this.contactHeading}}
                  </h2>
                </div>

                <div data-reveal {{reveal delay=80}}>
                  <p class="text-lede text-ash mt-9 max-w-[46ch]">
                    {{this.contactNote}}
                  </p>
                </div>
              </div>

              <div
                data-reveal
                {{reveal delay=140}}
                class="hidden lg:col-span-4 lg:flex lg:flex-col lg:items-end"
              >
                <div
                  class="relative w-full max-w-[17rem] border border-[rgba(20,34,32,0.14)] bg-[#e2dbd2]/55 p-3"
                >
                  <AsciiScene @variant="spec" class="h-44 w-full" />
                  <div
                    class="mt-2 flex items-center justify-between border-t border-[rgba(20,34,32,0.12)] pt-2"
                  >
                    <span class="meta text-[10px]">FIG 06 // EARTH</span>
                    <span class="meta text-signal text-[10px]">23.5&deg;</span>
                  </div>
                </div>
              </div>
            </div>

            <ul class="mt-16 flex flex-col md:mt-20">
              {{#each this.channels as |channel|}}
                <li data-reveal {{reveal}} class="hairline-t">
                  <a
                    href={{channel.href}}
                    target={{if channel.external "_blank"}}
                    rel={{if channel.external "noreferrer noopener"}}
                    class="group flex flex-wrap items-baseline justify-between gap-x-10 gap-y-2 py-7"
                  >
                    <span class="meta shrink-0">{{channel.label}}</span>
                    <span
                      class="font-display text-bone group-hover:text-signal inline-flex min-w-0 items-center gap-3 text-[clamp(1.125rem,2.2vw+0.5rem,2rem)] tracking-[-0.02em] transition-colors duration-300"
                    >
                      <span class="truncate">{{channel.value}}</span>
                      <IconArrowUpRight
                        class="text-steel group-hover:text-signal size-[0.8em] shrink-0 transition-colors duration-300"
                      />
                    </span>
                  </a>
                </li>
              {{/each}}
            </ul>
          </div>
        </div>
      </div>
    </section>
  </template>
}
