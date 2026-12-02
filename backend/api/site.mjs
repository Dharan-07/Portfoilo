import prisma from '../db/client.mjs';

export async function getSiteSettings() {
  return prisma.siteSetting.findUnique({
    where: { id: 'main' },
  });
}

export async function updateSiteSettings(data) {
  return prisma.siteSetting.upsert({
    where: { id: 'main' },
    update: data,
    create: { id: 'main', ...data },
  });
}
