const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function checkDb() {
  const subjects = await prisma.subject.findMany({ include: { topics: true } });
  console.log(`Found ${subjects.length} subjects.`);
  for (const s of subjects) {
    console.log(`- ${s.name} (${s.level}): ${s.topics.length} topics`);
  }
}

checkDb()
  .catch(console.error)
  .finally(() => prisma.$disconnect());
