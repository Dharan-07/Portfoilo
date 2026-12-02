import prisma from '../db/client.mjs';

export async function getProjects() {
  return prisma.project.findMany({
    orderBy: { plate: 'asc' },
  });
}

export async function getProjectById(id) {
  return prisma.project.findUnique({
    where: { id },
  });
}

export async function upsertProject(data) {
  return prisma.project.upsert({
    where: { id: data.id },
    update: data,
    create: data,
  });
}

export async function deleteProject(id) {
  return prisma.project.delete({
    where: { id },
  });
}
