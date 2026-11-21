import Component from '@glimmer/component';
import { IconArrowUpRight } from 'dharanish-portfolio/components/icons';
import reveal from 'dharanish-portfolio/modifiers/reveal';
import { site } from 'dharanish-portfolio/data/site';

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
  /** Email only appears once VITE_CONTACT_EMAIL is set. */
  get channels(): Channel[] {
    const channels: Channel[] = [];

    if (site.email) {
      channels.push({
        label: 'Email',
        value: site.email,
        href: `mailto:${site.email}`,
        external: false,
      });
    }

    channels.push(
      {
        label: 'GitHub',
        value: site.githubHandle,
        href: site.github,
        external: true,
      },
      {
        label: 'LinkedIn',
        value: site.linkedinHandle,
        href: site.linkedin,
        external: true,
      },
    );

    return channels;
  }

  <template>
    <section
      id="contact"
      aria-labelledby="contact-heading"
      class="hairline-t scroll-mt-24 py-28 md:py-40"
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
            <div data-reveal {{reveal}}>
              <h2
                id="contact-heading"
                class="font-editorial text-bone max-w-[20ch] text-[clamp(2.25rem,6vw+0.5rem,5.5rem)] leading-[0.98] tracking-[-0.015em] italic"
              >
                Have something interesting to build?
              </h2>
            </div>

            <div data-reveal {{reveal delay=80}}>
              <p class="text-lede text-ash mt-9 max-w-[46ch]">
                I am looking for backend and systems work, and I am always glad
                to talk about a hard problem — or about cameras.
              </p>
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
