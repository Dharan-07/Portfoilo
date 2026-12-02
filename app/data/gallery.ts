export const galleryCategories = [
  'Photography',
  'Cinematic Frames',
  'Visual Experiments',
  'Filmmaking',
] as const;

export type GalleryCategory = (typeof galleryCategories)[number];

export type Aspect = 'portrait' | 'landscape' | 'square' | 'tall' | 'wide';

/** Anything FrameImage can draw — gallery entries and project stills alike. */
export type FrameLike = {
  /** Frame number, as it would read on a contact sheet. */
  frame: string;
  /** Shot-list entry: what belongs in this slot. */
  caption: string;
  /** Drives the grid footprint, so the layout stays asymmetrical. */
  aspect: Aspect;
  /**
   * Empty until a real photograph is added. Drop files in
   * /public/visuals and set this to e.g. "/visuals/frame-01.jpg";
   * the FrameImage component swaps the placeholder for an <img> automatically.
   */
  src: string;
  /** Written alt text. Required once `src` is set. */
  alt?: string;
  /** Hue (deg) for the placeholder's tonal cast — keeps the grid varied. */
  hue: number;
};

export type Frame = FrameLike & {
  id: string;
  category: GalleryCategory;
};

export const frames: Frame[] = [
  {
    id: 'f01',
    frame: '01',
    category: 'Cinematic Frames',
    caption: 'Festival night canopy, radiating bunting and available light',
    aspect: 'tall',
    src: '/visuals/festival-lights.jpg',
    alt: 'Night festival lights with colorful triangular bunting radiating from a loudspeaker pole against a dark sky',
    hue: 35,
  },
  {
    id: 'f02',
    frame: '02',
    category: 'Photography',
    caption: 'McCafé interior, neon typography and architectural geometry',
    aspect: 'tall',
    src: '/visuals/mccafe-interior.jpg',
    alt: 'McCafé illuminated warm signage under a perforated acoustic ceiling with suspended linear tube lights',
    hue: 25,
  },
  {
    id: 'f03',
    frame: '03',
    category: 'Visual Experiments',
    caption: 'Bird cloud study, ethereal pareidolia in cyan sky',
    aspect: 'portrait',
    src: '/visuals/bird-cloud.jpg',
    alt: 'Cirrus cloud formation resembling a bird soaring through an azure sky',
    hue: 200,
  },
  {
    id: 'f04',
    frame: '04',
    category: 'Filmmaking',
    caption: 'Cumulus cloud ascent, vertical midday atmosphere',
    aspect: 'portrait',
    src: '/visuals/cumulus-sky.jpg',
    alt: 'Towering cumulus cloud formation billowing into a brilliant blue sky',
    hue: 215,
  },
];

/** Dharanish's portrait — used in the About section. */
export const portraitFrame: Frame = {
  id: 'portrait',
  frame: '00',
  category: 'Photography',
  caption: 'Dharanish A — portrait',
  aspect: 'portrait',
  src: '/visuals/dharanish-about.jpg',
  alt: 'Dharanish A in a mirror portrait',
  hue: 210,
};
