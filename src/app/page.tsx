import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";
import { Hero } from "@/components/sections/Hero";
import { About } from "@/components/sections/About";
import { Engineering } from "@/components/sections/Engineering";
import { Projects } from "@/components/sections/Projects";
import { Creative } from "@/components/sections/Creative";
import { CurrentlyExploring } from "@/components/sections/CurrentlyExploring";
import { Contact } from "@/components/sections/Contact";

export default function Home() {
  return (
    <>
      <Navbar />
      <main id="main">
        <Hero />
        <About />
        <Engineering />
        <Projects />
        <Creative />
        <CurrentlyExploring />
        <Contact />
      </main>
      <Footer />
    </>
  );
}
