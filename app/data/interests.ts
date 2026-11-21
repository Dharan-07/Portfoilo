/**
 * `familiarity` separates hands-on experience from active reading, so the page
 * can say which is which instead of implying mastery of everything listed.
 */
export type Familiarity = 'worked' | 'exploring';

export type Interest = {
  name: string;
  familiarity: Familiarity;
};

export type InterestGroup = {
  id: string;
  title: string;
  note: string;
  items: Interest[];
};

export const interestGroups: InterestGroup[] = [
  {
    id: 'backend',
    title: 'Backend & Systems',
    note: 'Where most of my build time goes — APIs, data models, and the shape of a service under load.',
    items: [
      { name: 'Node.js', familiarity: 'worked' },
      { name: 'TypeScript', familiarity: 'worked' },
      { name: 'PostgreSQL', familiarity: 'worked' },
      { name: 'APIs', familiarity: 'worked' },
      { name: 'Redis', familiarity: 'exploring' },
      { name: 'Go', familiarity: 'exploring' },
      { name: 'Distributed Systems', familiarity: 'exploring' },
      { name: 'System Design', familiarity: 'exploring' },
    ],
  },
  {
    id: 'blockchain',
    title: 'Blockchain Infrastructure',
    note: 'Less about tokens, more about the data layer — how chain state becomes something you can query.',
    items: [
      { name: 'Solidity', familiarity: 'worked' },
      { name: 'Smart Contracts', familiarity: 'worked' },
      { name: 'EVM', familiarity: 'exploring' },
      { name: 'Blockchain Indexing', familiarity: 'exploring' },
      { name: 'On-chain Analytics', familiarity: 'exploring' },
      { name: 'Wallet Intelligence', familiarity: 'exploring' },
    ],
  },
  {
    id: 'ai',
    title: 'AI & Data',
    note: 'Mostly the plumbing: how inference gets served, and how data arrives clean enough to use.',
    items: [
      { name: 'AI Agents', familiarity: 'worked' },
      { name: 'LLMs', familiarity: 'worked' },
      { name: 'AI Inference', familiarity: 'exploring' },
      { name: 'Data Pipelines', familiarity: 'exploring' },
      { name: 'Computer Vision', familiarity: 'exploring' },
    ],
  },
  {
    id: 'infra',
    title: 'Infrastructure & Security',
    note: 'Linux is where I am most at home. The rest is a long, enjoyable climb.',
    items: [
      { name: 'Linux', familiarity: 'worked' },
      { name: 'Docker', familiarity: 'worked' },
      { name: 'Networking', familiarity: 'exploring' },
      { name: 'AWS', familiarity: 'exploring' },
      { name: 'Kubernetes', familiarity: 'exploring' },
      { name: 'Cybersecurity', familiarity: 'exploring' },
    ],
  },
  {
    id: 'finance',
    title: 'Financial Systems',
    note: 'A newer interest. Markets are the strictest latency requirement I know of.',
    items: [
      { name: 'Market Data Systems', familiarity: 'exploring' },
      { name: 'Algorithmic Trading', familiarity: 'exploring' },
      { name: 'Quantitative Finance', familiarity: 'exploring' },
      { name: 'Trading Infrastructure', familiarity: 'exploring' },
    ],
  },
];
