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
    caption: 'Night street, available light, shallow depth',
    aspect: 'wide',
    src: '',
    hue: 220,
  },
  {
    id: 'f02',
    frame: '02',
    category: 'Photography',
    caption: 'Portrait, single source, hard shadow',
    aspect: 'portrait',
    src: '',
    hue: 25,
  },
  {
    id: 'f03',
    frame: '03',
    category: 'Visual Experiments',
    caption: 'Long exposure, moving light',
    aspect: 'square',
    src: '',
    hue: 265,
  },
  {
    id: 'f04',
    frame: '04',
    category: 'Photography',
    caption: 'Architecture, early morning, hard geometry',
    aspect: 'tall',
    src: '',
    hue: 200,
  },
  {
    id: 'f05',
    frame: '05',
    category: 'Cinematic Frames',
    caption: 'Interior, practical lamps, warm key',
    aspect: 'landscape',
    src: '',
    hue: 35,
  },
  {
    id: 'f06',
    frame: '06',
    category: 'Filmmaking',
    caption: 'Handheld follow, subject centre frame',
    aspect: 'landscape',
    src: '',
    hue: 180,
  },
  {
    id: 'f07',
    frame: '07',
    category: 'Visual Experiments',
    caption: 'Reflection study, split field',
    aspect: 'square',
    src: '',
    hue: 300,
  },
  {
    id: 'f08',
    frame: '08',
    category: 'Photography',
    caption: 'Rain, backlit, high contrast',
    aspect: 'portrait',
    src: '',
    hue: 210,
  },
  {
    id: 'f09',
    frame: '09',
    category: 'Filmmaking',
    caption: 'Static wide, figure entering frame',
    aspect: 'wide',
    src: '',
    hue: 15,
  },
  {
    id: 'f10',
    frame: '10',
    category: 'Cinematic Frames',
    caption: 'Dusk exterior, colour held in the sky',
    aspect: 'landscape',
    src: '',
    hue: 245,
  },
  {
    id: 'f11',
    frame: '11',
    category: 'Visual Experiments',
    caption: 'Grain study, pushed exposure',
    aspect: 'square',
    src: '',
    hue: 60,
  },
  {
    id: 'f12',
    frame: '12',
    category: 'Photography',
    caption: 'Detail, close focus, soft falloff',
    aspect: 'tall',
    src: '',
    hue: 155,
  },
];

/** Replace `src` with a real portrait, e.g. "/visuals/portrait.jpg". */
export const portraitFrame: Frame = {
  id: 'portrait',
  frame: '00',
  category: 'Photography',
  caption: 'Portrait slot',
  aspect: 'portrait',
  src: '',
  hue: 210,
};
