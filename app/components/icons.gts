import type { TOC } from '@ember/component/template-only';

/**
 * Lucide React is React-only. These are the same icons, drawn from the
 * verified path data in lucide-static v1.77.0 (ISC) and inlined so the site
 * carries no icon dependency. Add more by copying the <path> data from
 * https://lucide.dev — keep the 24x24 viewBox.
 */

type IconSignature = { Element: SVGSVGElement };
type Icon = TOC<IconSignature>;

const Svg: TOC<{ Element: SVGSVGElement; Blocks: { default: [] } }> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    width="24"
    height="24"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    stroke-width="1.5"
    stroke-linecap="round"
    stroke-linejoin="round"
    aria-hidden="true"
    focusable="false"
    ...attributes
  >
    {{yield}}
  </svg>
</template>;

export const IconMenu: Icon = <template>
  <Svg ...attributes>
    <path d="M4 5h16" />
    <path d="M4 12h16" />
    <path d="M4 19h16" />
  </Svg>
</template>;

export const IconX: Icon = <template>
  <Svg ...attributes>
    <path d="M18 6 6 18" />
    <path d="m6 6 12 12" />
  </Svg>
</template>;

export const IconPlus: Icon = <template>
  <Svg ...attributes>
    <path d="M5 12h14" />
    <path d="M12 5v14" />
  </Svg>
</template>;

export const IconMinus: Icon = <template>
  <Svg ...attributes>
    <path d="M5 12h14" />
  </Svg>
</template>;

export const IconArrowUpRight: Icon = <template>
  <Svg ...attributes>
    <path d="M7 7h10v10" />
    <path d="M7 17 17 7" />
  </Svg>
</template>;

export const IconArrowLeft: Icon = <template>
  <Svg ...attributes>
    <path d="m12 19-7-7 7-7" />
    <path d="M19 12H5" />
  </Svg>
</template>;

export const IconArrowRight: Icon = <template>
  <Svg ...attributes>
    <path d="M5 12h14" />
    <path d="m12 5 7 7-7 7" />
  </Svg>
</template>;

export const IconArrowDown: Icon = <template>
  <Svg ...attributes>
    <path d="M12 5v14" />
    <path d="m19 12-7 7-7-7" />
  </Svg>
</template>;

export const IconSparkle: Icon = <template>
  <svg
    viewBox="0 0 24 24"
    fill="currentColor"
    stroke="none"
    aria-hidden="true"
    focusable="false"
    ...attributes
  >
    <path
      d="M12 0L14.8 9.2L24 12L14.8 14.8L12 24L9.2 14.8L0 12L9.2 9.2L12 0Z"
    />
  </svg>
</template>;
