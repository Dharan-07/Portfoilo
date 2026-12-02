import { pageTitle } from 'ember-page-title';
import AsciiScene from 'dharanish-portfolio/components/ascii-scene';

<template>
  {{pageTitle "Dharanish A — Backend Engineer & Visual Storyteller"}}

  <AsciiScene @variant="hero" class="pointer-events-none fixed inset-0 z-[5]" />

  <AsciiScene @variant="hero" class="pointer-events-none fixed inset-0 z-[1]" />

  {{outlet}}

  <div
    aria-hidden="true"
    class="film-grain pointer-events-none fixed inset-0 z-100 opacity-[0.035] mix-blend-screen"
  ></div>
</template>
