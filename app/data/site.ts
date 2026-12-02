export const site = {
  name: 'Dharanish A',
  shortName: 'Dharanish',
  initial: 'D',
  role: 'Software Developer / Backend Engineer',
  tagline: 'Systems & Blockchain Enthusiast',
  headlineTechnical: 'Engineering systems.',
  headlineCinematic: 'Capturing perspectives.',
  statement:
    'I build software, explore complex systems, and find stories through a lens.',
  availability: 'Open to backend & systems roles',
  // Set VITE_CONTACT_EMAIL in .env.local to publish a real address.
  email: (import.meta.env.VITE_CONTACT_EMAIL as string | undefined) ?? '',
  github: 'https://github.com/Dharan-07',
  githubHandle: 'Dharan-07',
  linkedin: 'https://linkedin.com/in/0702dharanish',
  linkedinHandle: '0702dharanish',
  footer: 'Dharanish A — Built with curiosity.',

  // Editorial Section 01 (About) Content - HTML supported
  aboutGreeting: 'Hey! I\'m <span class="text-[#710508]">Dharanish</span>',
  aboutPortraitSrc: '/visuals/dharanish-about.jpg',
  aboutStory: `<p>Whether profiling a backend service under load, tracing an RPC call, or framing light on a sidewalk, I am always dissecting or creating something.</p>
<p class="mt-4">I focus on <strong class="text-[#142220]">distributed systems, blockchain infrastructure, and high-throughput pipelines</strong>. Most of what I know came from breaking things and finding out why.</p>
<p class="mt-4">Away from the terminal, I frame light through a 35mm lens. Learning its rules makes me a more disciplined engineer.</p>`,
  aboutExperience: `<div>
  <div class="flex items-baseline gap-2">
    <span class="font-mono text-sm font-bold text-[#710508]">2026</span>
    <span class="font-medium text-sm text-[#142220]">EVM &amp; Indexing</span>
  </div>
  <p class="mt-1 text-xs sm:text-[0.8125rem] text-[#5f706e] leading-normal">
    High-throughput block ingestion and mempool watcher pipelines.
  </p>
</div>
<div>
  <div class="flex items-baseline gap-2">
    <span class="font-mono text-sm font-bold text-[#710508]">2025</span>
    <span class="font-medium text-sm text-[#142220]">Consensus Engines</span>
  </div>
  <p class="mt-1 text-xs sm:text-[0.8125rem] text-[#5f706e] leading-normal">
    Raft deterministic state machine replication and gRPC in Go.
  </p>
</div>
<div>
  <div class="flex items-baseline gap-2">
    <span class="font-mono text-sm font-bold text-[#710508]">2024</span>
    <span class="font-medium text-sm text-[#142220]">Services &amp; APIs</span>
  </div>
  <p class="mt-1 text-xs sm:text-[0.8125rem] text-[#5f706e] leading-normal">
    Relational schema design, Docker runtimes, and client-side apps.
  </p>
</div>`,
  aboutStudies: `<p class="font-mono text-sm font-bold text-[#710508]">2022 &ndash; 2026</p>
<p class="text-xs sm:text-[0.8125rem] text-[#475a57]">B.Tech in Computer Science</p>`,
  aboutFocus: `<li class="flex items-center gap-2">
  <span class="text-[#710508] font-bold">&bull;</span>
  <span>Distributed Systems</span>
</li>
<li class="flex items-center gap-2">
  <span class="text-[#710508] font-bold">&bull;</span>
  <span>Protocol Indexing</span>
</li>
<li class="flex items-center gap-2">
  <span class="text-[#710508] font-bold">&bull;</span>
  <span>Inference Runtimes</span>
</li>
<li class="flex items-center gap-2">
  <span class="text-[#710508] font-bold">&bull;</span>
  <span>Cinematic Frames</span>
</li>`,
  aboutTools:
    'Go, Rust, TypeScript, Node.js, PostgreSQL, Docker, Linux, Solidity, Git, Premiere',

  // Section 02 (Engineering / Interests)
  engineeringHeading: 'Things I explore.',
  engineeringLede:
    'A map of where my attention goes, not a claim to have finished any of it.',
  engineeringLabelFilter: 'Filter list',
  engineeringLabelWorked: 'built with this',
  engineeringLabelExploring: 'currently learning',

  // Section 06 (Contact)
  contactHeading: 'Have something interesting to build?',
  contactNote:
    'I am looking for backend and systems work, and I am always glad to talk about a hard problem — or about cameras.',
  resumeUrl: '',
};

export type Section = {
  id: string;
  index: string;
  label: string;
  nav: string | null;
};

export const sections: Section[] = [
  { id: 'about', index: '01', label: 'About', nav: 'About' },
  { id: 'engineering', index: '02', label: 'Interests', nav: 'Engineering' },
  { id: 'projects', index: '03', label: 'Work', nav: 'Projects' },
  { id: 'visuals', index: '04', label: 'Visuals', nav: 'Visuals' },
  { id: 'exploring', index: '05', label: 'Current', nav: null },
  { id: 'contact', index: '06', label: 'Contact', nav: 'Contact' },
];

/** Ember templates cannot filter inline, so the nav list is derived here. */
export const navSections = sections.filter(
  (s): s is Section & { nav: string } => s.nav !== null,
);
