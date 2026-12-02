import prisma from '../db/client.mjs';

export async function getExploringEntries() {
  return prisma.exploringEntry.findMany({
    orderBy: { id: 'asc' },
  });
}

export async function createExploringEntry(data) {
  return prisma.exploringEntry.create({
    data,
  });
}

export async function deleteExploringEntry(id) {
  return prisma.exploringEntry.delete({
    where: { id: Number(id) },
  });
}
