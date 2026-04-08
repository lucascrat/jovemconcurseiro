import { PrismaClient } from '@prisma/client';
import { YouTubeService } from '../src/youtube.service';
import * as dotenv from 'dotenv';

dotenv.config();

const prisma = new PrismaClient();
const youtube = new YouTubeService();

const content = [
  {
    level: 'Fundamental',
    subjects: [
      { name: 'Português', topics: ['Alfabeto', 'Sílabas', 'Acentuação', 'Sinônimos/Antônimos', 'Pontuação'] },
      { name: 'Matemática', topics: ['4 Operações', 'MMC/MDC', 'Porcentagem', 'Medidas de Tempo e Espaço'] },
      { name: 'Conhecimentos Gerais', topics: ['História local', 'Meio Ambiente e Cidadania'] },
    ]
  },
  {
    level: 'Médio',
    subjects: [
      { name: 'Português', topics: ['Crase', 'Regência', 'Concordância', 'Orações Coordenadas/Subordinadas'] },
      { name: 'RLM', topics: ['Proposições', 'Tabela Verdade', 'Diagramas de Venn', 'Sequências'] },
      { name: 'Informática', topics: ['Windows 11', 'Office 365', 'Segurança da Informação', 'Redes'] },
      { name: 'Direito Administrativo', topics: ['LIMPE', 'Atos', 'Agentes Públicos'] },
      { name: 'Direito Constitucional', topics: ['Direitos Individuais (Art. 5º)', 'Nacionalidade', 'Organização do Estado'] },
    ]
  },
  {
    level: 'Superior',
    subjects: [
      { name: 'Português Avançado', topics: ['Coesão/Coerência', 'Redação Oficial', 'Semântica'] },
      { name: 'Administração Pública', topics: ['Gestão por Processos', 'Ética', 'Lei de Acesso à Informação'] },
      { name: 'AFO', topics: ['PPA', 'LDO', 'LOA', 'Lei de Responsabilidade Fiscal'] },
      { name: 'Estatística', topics: ['Média', 'Mediana', 'Moda', 'Probabilidade Avançada'] },
    ]
  }
];

async function main() {
  console.log('--- Iniciando Seed de Conteúdo ---');

  for (const levelGroup of content) {
    console.log(`\nNível: ${levelGroup.level}`);
    
    for (const subjectData of levelGroup.subjects) {
      // Tentar encontrar matéria existente para evitar duplicação em múltiplos seeds
      let subject = await prisma.subject.findFirst({
        where: { name: subjectData.name, level: levelGroup.level }
      });

      if (!subject) {
        subject = await prisma.subject.create({
          data: {
            name: subjectData.name,
            level: levelGroup.level,
            description: `Matéria de ${subjectData.name} para nível ${levelGroup.level}`
          }
        });
      }

      console.log(`  > Matéria: ${subjectData.name}`);

      for (let i = 0; i < subjectData.topics.length; i++) {
        const title = subjectData.topics[i];
        
        // Verificar se tópico já existe
        const existingTopic = await prisma.topic.findFirst({
          where: { title: title, subjectId: subject.id }
        });

        if (existingTopic) {
          console.log(`    - Tópico "${title}" já existe. Pulando...`);
          continue;
        }

        // Buscar vídeo no YouTube
        let videoUrl = null;
        try {
          console.log(`    - Buscando vídeo para: ${title}...`);
          const video = await youtube.searchStudyVideo(`${subjectData.name} ${title}`);
          if (video) {
            videoUrl = video.videoUrl;
            console.log(`      ✓ Encontrado: ${video.title}`);
          }
        } catch (e) {
          console.error(`      x Erro ao buscar vídeo: ${e}`);
        }

        await prisma.topic.create({
          data: {
            subjectId: subject.id,
            title: title,
            videoUrl: videoUrl,
            order: i,
            content: `Conteúdo de estudo para ${title}. Assista ao vídeo para uma explicação detalhada.`
          }
        });
      }
    }
  }

  console.log('\n--- Seed Concluído com Sucesso! ---');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
