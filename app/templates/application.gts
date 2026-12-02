import { pageTitle } from 'ember-page-title';

<template>
  {{pageTitle "Dharanish A — Backend Engineer & Visual Storyteller"}}

  {{outlet}}

  <div
    aria-hidden="true"
    class="film-grain pointer-events-none fixed inset-0 z-100 opacity-[0.035] mix-blend-screen"
  ></div>
</template>
