import prisma from '../db/client.mjs';

export async function getInterests() {
  return prisma.interestGroup.findMany({
    orderBy: { sort_order: 'asc' },
  });
}

export async function upsertInterests(groups) {
  // Clear and rewrite groups in transaction or batch
  return prisma.$transaction(async (tx) => {
    await tx.interestGroup.deleteMany({});
    const records = groups.map((g, idx) => ({
      id: g.id || `group-${idx}`,
      title: g.title,
      note: g.note || '',
      items: g.items || [],
      sort_order: idx,
    }));
    return tx.interestGroup.createMany({
      data: records,
    });
  });
}
