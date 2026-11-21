export const site = {
  name: "Dharanish A",
  shortName: "Dharanish",
  initial: "D",
  role: "Software Developer / Backend Engineer",
  tagline: "Systems & Blockchain Enthusiast",
  headline: ["Engineering systems.", "Capturing perspectives."],
  statement:
    "I build software, explore complex systems, and find stories through a lens.",
  intro:
    "A developer drawn to the layer underneath — how requests travel, how state is kept, how a system holds together under load. Away from the terminal, the same curiosity points at a lens.",
  availability: "Open to backend & systems roles",
  // Set NEXT_PUBLIC_CONTACT_EMAIL in .env.local to publish a real address.
  email: process.env.NEXT_PUBLIC_CONTACT_EMAIL ?? "",
  links: {
    github: "https://github.com/Dharan-07",
    linkedin: "https://linkedin.com/in/0702dharanish",
  },
  footer: "Dharanish A — Built with curiosity.",
} as const;

export const sections = [
  { id: "about", index: "01", label: "About", nav: "About" },
  { id: "engineering", index: "02", label: "Interests", nav: "Engineering" },
  { id: "projects", index: "03", label: "Work", nav: "Projects" },
  { id: "visuals", index: "04", label: "Visuals", nav: "Visuals" },
  { id: "exploring", index: "05", label: "Current", nav: null },
  { id: "contact", index: "06", label: "Contact", nav: "Contact" },
] as const;
