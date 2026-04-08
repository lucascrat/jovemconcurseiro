import express from 'express';
import dotenv from 'dotenv';
import cors from 'cors';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { PrismaClient } from '@prisma/client';
import { YouTubeService } from './youtube.service';

dotenv.config();

const app = express();
const prisma = new PrismaClient();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date() });
});

const JWT_SECRET = process.env.JWT_SECRET || 'fallback_secret';

// AUTH ENDPOINTS
app.post('/api/auth/register', async (req, res) => {
  try {
    const { name, email, password } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({ error: 'Todos os campos são obrigatórios' });
    }

    const existingUser = await prisma.user.findUnique({ where: { email } });
    if (existingUser) {
      return res.status(400).json({ error: 'E-mail já cadastrado' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const user = await prisma.user.create({
      data: {
        name,
        email,
        password_hash: hashedPassword,
      },
    });

    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });

    res.status(201).json({ user, token });
  } catch (error) {
    res.status(500).json({ error: 'Erro ao criar usuário' });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) {
      return res.status(401).json({ error: 'Credenciais inválidas' });
    }

    const isPasswordValid = await bcrypt.compare(password, user.password_hash);
    if (!isPasswordValid) {
      return res.status(401).json({ error: 'Credenciais inválidas' });
    }

    const token = jwt.sign({ userId: user.id }, JWT_SECRET, { expiresIn: '7d' });

    res.json({ user, token });
  } catch (error) {
    res.status(500).json({ error: 'Erro ao realizar login' });
  }
});

// Endpoint para buscar questões baseado em banca
app.get('/api/questions', async (req, res) => {
  try {
    const banca = req.query.banca as string;
    
    const filters: any = {};
    if (banca) {
      filters.banca = banca;
    }

    const questions = await prisma.question.findMany({
      where: filters,
      include: {
        topic: true
      },
      take: 20 // Limite para paginação
    });

    res.json(questions);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch questions' });
  }
});

// Endpoint para motor de busca do YouTube Data API
// CURRICULUM ENDPOINTS

// Listar todas as matérias (opcionalmente filtrado por nível)
app.get('/api/subjects', async (req, res) => {
  try {
    const { level } = req.query;
    const filter: any = {};
    if (level) filter.level = level as string;

    const subjects = await prisma.subject.findMany({
      where: filter,
      orderBy: [
        { level: 'asc' },
        { name: 'asc' }
      ]
    });
    res.json(subjects);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao buscar matérias' });
  }
});

// Listar tópicos de uma matéria
app.get('/api/subjects/:id/topics', async (req, res) => {
  try {
    const { id } = req.params;
    const topics = await prisma.topic.findMany({
      where: { subjectId: id },
      orderBy: { order: 'asc' }
    });
    res.json(topics);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao buscar tópicos' });
  }
});

// Detalhes de um tópico (incluindo conteúdo PDF)
app.get('/api/topics/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const topic = await prisma.topic.findUnique({
      where: { id },
      include: { subject: true }
    });
    if (!topic) return res.status(404).json({ error: 'Tópico não encontrado' });
    res.json(topic);
  } catch (error) {
    res.status(500).json({ error: 'Erro ao buscar detalhe do tópico' });
  }
});

if (process.env.NODE_ENV !== 'production') {
  app.listen(PORT, () => {
    console.log(`Server is running on port ${PORT}`);
  });
}

export default app;
