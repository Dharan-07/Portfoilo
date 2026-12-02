import type { TOC } from '@ember/component/template-only';
import { site } from 'dharanish-portfolio/data/site';

export interface SiteFooterSignature {
  Element: HTMLElement;
}

const SiteFooter: TOC<SiteFooterSignature> = <template>
  <footer class="hairline-t relative z-10" ...attributes>
    <div
      class="shell flex flex-wrap items-center justify-between gap-x-8 gap-y-3 py-8"
    >
      <p class="meta text-ash normal-case">{{site.footer}}</p>
      <a
        href="#top"
        class="meta text-smoke hover:text-bone transition-colors duration-300"
      >
        Back to top
      </a>
    </div>
  </footer>
</template>;

export default SiteFooter;
