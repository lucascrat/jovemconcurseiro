const { PrismaClient } = require('@prisma/client');
const fs = require('fs');
const path = require('path');
const { PDFParse } = require('pdf-parse');

const prisma = new PrismaClient();
const materialDir = 'd:/jovemconcurseiro/material';

const categorizeFile = (fileName) => {
  const name = fileName.toLowerCase();
  
  if (name.includes('fundamental') || name.includes('conhecimento gerais') || name.includes('atualidades')) {
    if (name.includes('portugues')) return { subject: 'Português', level: 'Fundamental' };
    if (name.includes('matematica')) return { subject: 'Matemática', level: 'Fundamental' };
    return { subject: 'Conhecimentos Gerais', level: 'Fundamental' };
  }

  if (name.includes('administração pública') || name.includes('superior') || name.includes('estatistica')) {
    if (name.includes('estatistica')) return { subject: 'Estatística', level: 'Superior' };
    if (name.includes('portugues')) return { subject: 'Português Avançado', level: 'Superior' };
    return { subject: 'Administração Pública', level: 'Superior' };
  }

  if (name.includes('constitucional')) return { subject: 'Direito Constitucional', level: 'Médio' };
  if (name.includes('administrativo')) return { subject: 'Direito Administrativo', level: 'Médio' };
  if (name.includes('informatica')) return { subject: 'Informática', level: 'Médio' };
  if (name.includes('logico') || name.includes('rlm')) return { subject: 'RLM', level: 'Médio' };
  if (name.includes('penal')) return { subject: 'Direito Penal', level: 'Médio' };
  if (name.includes('etica')) return { subject: 'Ética na Administração Pública', level: 'Médio' };
  if (name.includes('processual')) return { subject: 'Direito Processual', level: 'Médio' };
  
  return { subject: 'Português', level: 'Médio' };
};

async function ingestAll() {
  console.log('--- Iniciando Ingestão de Apostilas (v2 API) ---');
  
  const files = fs.readdirSync(materialDir).filter((f) => f.endsWith('.pdf'));
  console.log(`Encontrados ${files.length} arquivos PDF.`);

  for (const file of files) {
    const { subject: subjectName, level } = categorizeFile(file);
    console.log(`\nProcessando: ${file}`);

    try {
      const dataBuffer = fs.readFileSync(path.join(materialDir, file));
      const parser = new PDFParse({ data: dataBuffer });
      const data = await parser.getText();
      await parser.destroy();
      
      const cleanText = data.text.replace(/\0/g, '').trim();
      const textContent = cleanText.substring(0, 15000) + (cleanText.length > 15000 ? '\n\n[...]' : '');

      let subject = await prisma.subject.findFirst({
        where: { name: subjectName, level: level }
      });

      if (!subject) {
        subject = await prisma.subject.create({
          data: { name: subjectName, level: level, description: `Material de ${subjectName} extraído automaticamente.` }
        });
      }

      const topicTitle = `Extra: ${file.replace('.pdf', '')}`;
      const topicId = `pdf-${file.replace(/[^a-zA-Z0-9]/g, '-')}`.toLowerCase().substring(0, 100);
      
      await prisma.topic.upsert({
        where: { id: topicId },
        update: { content: textContent },
        create: {
          id: topicId,
          subjectId: subject.id,
          title: topicTitle,
          content: textContent,
          order: 99
        }
      });

      console.log(`  ✓ OK: ${subjectName} (${level}) - ${data.total} pgs.`);
    } catch (error) {
      console.error(`  x Erro em ${file}:`, error);
    }
  }

  console.log('\n--- Ingestão Concluída! ---');
}

ingestAll()
  .catch(console.error)
  .finally(() => prisma.$disconnect());
