FROM node:20-alpine AS builder

WORKDIR /app

# Copia os arquivos de configuração
COPY package*.json ./
COPY tsconfig.json ./
COPY prisma ./prisma/

# Instala todas as dependências gerando também o prisma client
RUN npm install

# Copia o restante do código
COPY . .

# Compila o projeto (se houver build step para TS - usando tsc)
RUN npx tsc

# Imagem final de produção
FROM node:20-alpine

WORKDIR /app

COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/prisma ./prisma

EXPOSE 3000

# Script de start roda as migrations e inicia o servidor
CMD npx prisma migrate deploy && node dist/index.js
