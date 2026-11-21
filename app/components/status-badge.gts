import Component from '@glimmer/component';
import type { ProjectStatus } from 'dharanish-portfolio/data/projects';

const DOT: Record<ProjectStatus, string> = {
  'In development': 'bg-signal',
  Built: 'bg-bone/70',
  Experiment: 'bg-smoke/60',
};

export interface StatusBadgeSignature {
  Element: HTMLSpanElement;
  Args: { status: ProjectStatus };
}

export default class StatusBadge extends Component<StatusBadgeSignature> {
  get dotClass(): string {
    return DOT[this.args.status];
  }

  <template>
    <span
      class="meta inline-flex items-center gap-2 whitespace-nowrap"
      ...attributes
    >
      <span
        aria-hidden="true"
        class="size-1.5 shrink-0 rounded-full {{this.dotClass}}"
      ></span>
      <span class="text-ash normal-case">{{@status}}</span>
    </span>
  </template>
}
