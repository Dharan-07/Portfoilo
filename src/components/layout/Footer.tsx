import { site } from "@/data/site";

export function Footer() {
  return (
    <footer className="hairline-t">
      <div className="shell flex flex-wrap items-center justify-between gap-x-8 gap-y-3 py-8">
        <p className="meta text-ash normal-case">{site.footer}</p>
        <a
          href="#top"
          className="meta text-smoke hover:text-bone transition-colors duration-300"
        >
          Back to top
        </a>
      </div>
    </footer>
  );
}
