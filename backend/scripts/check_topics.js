const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function checkDb() {
  const topics = await prisma.topic.findMany({ take: 5 });
  console.log(JSON.stringify(topics, null, 2));
}

checkDb()
  .catch(console.error)
  .finally(() => prisma.$disconnect());
