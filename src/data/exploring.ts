export type Entry = {
  id: string;
  topic: string;
  /** Written as a journal line — what the current question actually is. */
  note: string;
};

export const exploring: Entry[] = [
  {
    id: "e1",
    topic: "Backend & distributed systems",
    note: "Reading about consensus and replication, and trying to understand failure modes before I need them in production.",
  },
  {
    id: "e2",
    topic: "Cloud infrastructure",
    note: "Moving from 'it runs on my machine' to deployments I can reason about — containers, networking, and what the bill is actually for.",
  },
  {
    id: "e3",
    topic: "AI-powered applications",
    note: "Mostly the serving layer: where inference belongs in a request path, and what to cache.",
  },
  {
    id: "e4",
    topic: "Blockchain data infrastructure",
    note: "Indexing chain state into something queryable. The interesting problem is reorgs, not reads.",
  },
  {
    id: "e5",
    topic: "Cinematography & visual storytelling",
    note: "Working on holding a shot longer than feels comfortable, and on lighting with one source well instead of three badly.",
  },
];
