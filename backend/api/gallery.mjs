import prisma from '../db/client.mjs';

export async function getGalleryFrames() {
  return prisma.galleryFrame.findMany({
    orderBy: { frame: 'asc' },
  });
}

export async function upsertGalleryFrame(data) {
  return prisma.galleryFrame.upsert({
    where: { id: data.id },
    update: data,
    create: data,
  });
}

export async function deleteGalleryFrame(id) {
  return prisma.galleryFrame.delete({
    where: { id },
  });
}
