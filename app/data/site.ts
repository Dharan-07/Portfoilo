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
