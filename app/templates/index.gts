import NavBar from 'dharanish-portfolio/components/nav-bar';
import SiteFooter from 'dharanish-portfolio/components/site-footer';
import Hero from 'dharanish-portfolio/components/sections/hero';
import About from 'dharanish-portfolio/components/sections/about';
import Engineering from 'dharanish-portfolio/components/sections/engineering';
import Projects from 'dharanish-portfolio/components/sections/projects';
import Creative from 'dharanish-portfolio/components/sections/creative';
import CurrentlyExploring from 'dharanish-portfolio/components/sections/currently-exploring';
import Contact from 'dharanish-portfolio/components/sections/contact';

<template>
  <a
    href="#main"
    class="focus-visible:bg-signal focus-visible:text-meta sr-only focus-visible:not-sr-only focus-visible:fixed focus-visible:top-4 focus-visible:left-4 focus-visible:z-200 focus-visible:px-4 focus-visible:py-2 focus-visible:font-mono focus-visible:tracking-widest focus-visible:text-cream focus-visible:uppercase"
  >
    Skip to content
  </a>

  <NavBar />

  <main id="main">
    <Hero />
    <About />
    <Engineering />
    <Projects />
    <Creative />
    <CurrentlyExploring />
    <Contact />
  </main>

  <SiteFooter />
</template>
