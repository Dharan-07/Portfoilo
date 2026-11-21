export type ProjectStatus = 'In development' | 'Built' | 'Experiment';

export type Project = {
  id: string;
  /** Plate number, in the order the work is catalogued on the page. */
  plate: string;
  title: string;
  summary: string;
  status: ProjectStatus;
  year: string;
  stack: string[];
  /** Left empty on purpose — add the real URL rather than a guessed one. */
  repo: string;
  /** Drop a file in /public/projects and point here, e.g. "/projects/x.jpg". */
  image: string;
  /** Expanded case study. Each paragraph renders as its own block. */
  caseStudy: string[];
  /** Hue (deg) for the placeholder's tonal cast. */
  hue: number;
  featured?: boolean;
};

export const projects: Project[] = [
  {
    id: 'galleryship',
    plate: '01',
    title: 'GalleryShip',
    summary:
      'A media gallery you search with language instead of filenames. Upload a library, then ask it for the frame you half-remember.',
    status: 'In development',
    year: '2026',
    stack: [
      'Node.js',
      'TypeScript',
      'Express',
      'PostgreSQL',
      'Prisma',
      'JWT',
      'Zod',
    ],
    repo: '',
    image: '',
    hue: 215,
    featured: true,
    caseStudy: [
      'GalleryShip started from a problem I kept hitting as someone who shoots: a drive full of images is effectively write-only. Filenames are serial numbers, folders are dates, and the only index is memory. I wanted to describe a frame and have the library find it.',
      'The work so far has been mostly backend. A typed Express service handles ingest, ownership and access, with Prisma over PostgreSQL for the media and user models and Zod validating at every boundary so malformed payloads never reach the database. Auth is JWT-based with the session logic kept deliberately boring.',
      'The interesting part is the search path. Image intelligence produces descriptors at upload time, which are stored alongside the media record rather than recomputed per query, so searching stays cheap as the library grows. Getting that write-time/read-time split right is the core design question of the project.',
      'Still in development. The pieces I am working through now are media variants, pagination that holds up on large libraries, and tightening the relevance of the AI-assisted search.',
    ],
  },
  {
    id: 'bookmark-graphql',
    plate: '02',
    title: 'Bookmark Manager GraphQL API',
    summary:
      'A schema-first GraphQL API on Bun — built to learn what a typed schema buys you once it, the resolvers and the database all have to agree.',
    status: 'Built',
    year: '2025',
    stack: ['Bun', 'TypeScript', 'GraphQL Yoga', 'Prisma'],
    repo: '',
    image: '',
    hue: 160,
    caseStudy: [
      'I had written plenty of REST endpoints and wanted to understand GraphQL properly rather than by analogy. Bookmarks were a small enough domain that the API design stayed the subject instead of the business logic.',
      'The approach was schema-first: define the types and operations, then make the resolvers and the Prisma models line up behind them. Doing it in that order is what made the tradeoff legible to me — the schema becomes the contract, and a mismatch shows up as a type error rather than a runtime surprise.',
      'Running it on Bun was a second, separate experiment: how much of the Node ecosystem actually carries over, and where it does not.',
    ],
  },
  {
    id: 'serialization-server',
    plate: '03',
    title: 'Serialization Server',
    summary:
      'A native Node HTTP server with no framework, comparing JSON, Protobuf and Avro on the same payloads.',
    status: 'Experiment',
    year: '2025',
    stack: ['Node.js', 'JSON', 'Protocol Buffers', 'Avro'],
    repo: '',
    image: '',
    hue: 35,
    caseStudy: [
      'Written to answer a question I could not answer from reading alone: what do you actually give up by sending JSON everywhere?',
      'No framework — just the http module — so that nothing between the socket and the handler was doing work I had not written. The server encodes and decodes the same payloads across JSON, Protobuf and Avro, which makes the differences in payload size and in how much schema you have to commit to up front concrete rather than theoretical.',
      'The takeaway that stuck: the schema requirement is the real tradeoff, not the bytes. Protobuf and Avro want you to decide on a shape early, and that decision is what buys the compactness.',
    ],
  },
  {
    id: 'vaultnet',
    plate: '04',
    title: 'VaultNet',
    summary:
      'A marketplace for models and datasets, built to find out which parts of it genuinely belong on-chain.',
    status: 'Experiment',
    year: '2025',
    stack: ['Solidity', 'IPFS', 'NFT', 'Tokenization'],
    repo: '',
    image: '',
    hue: 265,
    caseStudy: [
      'VaultNet was my way into smart contract development with something more structural than a toy token: a marketplace where models and datasets can be listed, owned and rewarded.',
      'Contracts in Solidity handle listings, ownership and NFT-based rewards. The artefacts themselves live on IPFS, with the chain holding references rather than payloads — which is the constraint that shaped most of the design.',
      'What I got out of it was a clearer sense of where a chain earns its keep. Provenance and ownership transfer map onto it well. Anything resembling a query does not.',
    ],
  },
  {
    id: 'chainlink-cli',
    plate: '05',
    title: 'Chainlink CLI',
    summary:
      'A small terminal tool that reads Chainlink price feeds directly from the chain.',
    status: 'Built',
    year: '2025',
    stack: ['Node.js', 'ethers.js', 'Chainlink'],
    repo: '',
    image: '',
    hue: 195,
    caseStudy: [
      'A deliberately small tool, written to get comfortable with ethers.js and with reading contract state rather than writing it.',
      'It connects to Chainlink aggregator contracts and pulls price data straight from the feed, handling the decimals and staleness details that make a raw on-chain read different from hitting a price API.',
      'Useful out of proportion to its size: it is the thing that made oracles stop being an abstraction for me.',
    ],
  },
  {
    id: 'facechain-verify',
    plate: '06',
    title: 'FaceChain Verify',
    summary:
      'An experiment at the seam between face identification and on-chain verification.',
    status: 'Experiment',
    year: '2025',
    stack: ['Computer Vision', 'Blockchain', 'Verification'],
    repo: '',
    image: '',
    hue: 300,
    caseStudy: [
      'An exploratory project joining two things I was reading about at the same time: face identification, and using a chain as a verification record.',
      'The engineering question was where to draw the line — what the vision model decides, versus what is worth committing to an immutable record. Biometric matching is probabilistic; a chain entry is permanent. Making those two meet forces you to be precise about what you are actually attesting to.',
      'Kept as an experiment rather than taken toward production. The identity and privacy questions it runs into deserve more care than a side project can give them.',
    ],
  },
];

export const featuredProject = projects.find((p) => p.featured) ?? projects[0]!;
export const catalogueProjects = projects.filter((p) => !p.featured);
