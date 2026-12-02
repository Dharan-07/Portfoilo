import prisma from '../db/client.mjs';

async function main() {
  console.log('Seeding portfolio database with Prisma (backend)...');

  // 1. Seed initial admin account
  const admin = await prisma.adminUser.upsert({
    where: { email: 'dharanishasd07@gmail.com' },
    update: {},
    create: {
      email: 'dharanishasd07@gmail.com',
      passwordHash: 'dharanish',
      name: 'Dharanish A',
      role: 'admin',
    },
  });
  console.log('Admin user ready:', admin.email);

  // 2. Seed initial site profile
  const site = await prisma.siteSetting.upsert({
    where: { id: 'main' },
    update: {},
    create: {
      id: 'main',
      name: 'Dharanish A',
      role: 'Software Developer & Backend Engineer',
      tagline: 'Distributed Systems · Protocol Engineering · Visual Narratives',
      headlineTechnical: 'ENGINEERING SYSTEMS.',
      headlineCinematic: 'FINDING STORIES.',
      statement:
        'Software developer and backend engineer focused on distributed systems, blockchain infrastructure, and high-throughput inference runtimes.',
      availability: 'Available for Select Projects & Roles',
      email: '',
      github: 'https://github.com/Dharan-07',
      linkedin: 'https://linkedin.com/in/0702dharanish',
    },
  });
  console.log('Site profile ready:', site.name);

  // 3. Seed initial projects
  const defaultProjects = [
    {
      id: 'galleryship',
      plate: '01',
      title: 'GalleryShip',
      summary:
        'Client-side zero-storage photography portfolio and direct delivery pipeline for independent cinematographers.',
      status: 'Shipped',
      year: '2026',
      stack: ['Next.js 16', 'TypeScript', 'Tailwind CSS', 'IndexedDB'],
      repo: '',
      image: '',
      caseStudy:
        'Engineered a zero-cost, privacy-first portfolio generator that client-renders multi-aspect contact sheets without persistent cloud hosting bills.',
      featured: true,
      hue: 210,
    },
    {
      id: 'block-indexer',
      plate: '02',
      title: 'EVM Block Pipeline & Indexer',
      summary:
        'High-throughput state change indexer and mempool watcher processing raw block bodies into queryable relational schemas.',
      status: 'In development',
      year: '2026',
      stack: ['Rust', 'PostgreSQL', 'Tokio', 'Alloy', 'Docker'],
      repo: '',
      image: '',
      caseStudy:
        'Streaming block ingestion engine utilizing worker pipelines to parse internal calls and event logs at sub-millisecond serialization latencies.',
      featured: false,
      hue: 155,
    },
    {
      id: 'distributed-consensus',
      plate: '03',
      title: 'Raft Consensus Engine',
      summary:
        'Deterministic state machine replication engine implementing dynamic leader election and log compaction algorithms.',
      status: 'Shipped',
      year: '2025',
      stack: ['Go', 'gRPC', 'Protobuf', 'etcd raft'],
      repo: '',
      image: '',
      caseStudy:
        'Complete Raft protocol implementation passing Jepsen network partition simulations and crash fault injection suites.',
      featured: false,
      hue: 35,
    },
  ];

  for (const proj of defaultProjects) {
    await prisma.project.upsert({
      where: { id: proj.id },
      update: {},
      create: proj,
    });
  }
  console.log(`Seeded ${defaultProjects.length} initial projects.`);

  console.log('Database seeding complete!');
}

main()
  .catch((e) => {
    console.error('Seeding error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
