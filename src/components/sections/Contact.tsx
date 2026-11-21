import { ArrowUpRight } from "lucide-react";
import { Reveal } from "@/components/ui/Reveal";
import { site } from "@/data/site";

type Channel = {
  label: string;
  value: string;
  href: string;
  external: boolean;
};

/** Email only appears once NEXT_PUBLIC_CONTACT_EMAIL is set. */
const channels: Channel[] = [
  ...(site.email
    ? [
        {
          label: "Email",
          value: site.email,
          href: `mailto:${site.email}`,
          external: false,
        },
      ]
    : []),
  {
    label: "GitHub",
    value: "Dharan-07",
    href: site.links.github,
    external: true,
  },
  {
    label: "LinkedIn",
    value: "0702dharanish",
    href: site.links.linkedin,
    external: true,
  },
];

export function Contact() {
  return (
    <section
      id="contact"
      aria-labelledby="contact-heading"
      className="hairline-t scroll-mt-24 py-28 md:py-40"
    >
      <div className="shell">
        <div className="margins">
          <div className="lg:sticky lg:top-28 lg:self-start">
            <p className="meta flex items-baseline gap-3 lg:flex-col lg:gap-2">
              <span className="text-bone/40 tabular-nums">06</span>
              <span>Contact</span>
            </p>
          </div>

          <div className="min-w-0">
            <Reveal>
              <h2
                id="contact-heading"
                className="font-editorial text-bone max-w-[20ch] text-[clamp(2.25rem,6vw+0.5rem,5.5rem)] leading-[0.98] tracking-[-0.015em] italic"
              >
                Have something interesting to build?
              </h2>
            </Reveal>

            <Reveal delay={0.08}>
              <p className="text-lede text-ash mt-9 max-w-[46ch]">
                I am looking for backend and systems work, and I am always glad
                to talk about a hard problem — or about cameras.
              </p>
            </Reveal>

            <ul className="mt-16 flex flex-col md:mt-20">
              {channels.map((channel) => (
                <Reveal key={channel.label} as="li" className="hairline-t">
                  <a
                    href={channel.href}
                    {...(channel.external
                      ? { target: "_blank", rel: "noreferrer noopener" }
                      : {})}
                    className="group flex flex-wrap items-baseline justify-between gap-x-10 gap-y-2 py-7"
                  >
                    <span className="meta shrink-0">{channel.label}</span>
                    <span className="font-display text-bone group-hover:text-signal inline-flex min-w-0 items-center gap-3 text-[clamp(1.125rem,2.2vw+0.5rem,2rem)] tracking-[-0.02em] transition-colors duration-300">
                      <span className="truncate">{channel.value}</span>
                      <ArrowUpRight
                        aria-hidden
                        className="text-steel group-hover:text-signal size-[0.8em] shrink-0 transition-colors duration-300"
                        strokeWidth={1.5}
                      />
                    </span>
                  </a>
                </Reveal>
              ))}
            </ul>
          </div>
        </div>
      </div>
    </section>
  );
}
