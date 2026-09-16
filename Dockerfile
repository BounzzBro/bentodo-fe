# ============================================================
# Dockerfile — Bento-do Frontend (Next.js Static Export)
# ============================================================

# Stage 1: Build static files
FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# Build akan menggunakan NEXT_PUBLIC_API_BASE_URL dari ARG
ARG NEXT_PUBLIC_API_BASE_URL=http://localhost:5000/api/v1
ENV NEXT_PUBLIC_API_BASE_URL=$NEXT_PUBLIC_API_BASE_URL

RUN npm run build

# Stage 2: Serve static files dengan nginx
FROM nginx:alpine AS runner

# Copy hasil build (folder 'out' dari Next.js static export)
COPY --from=builder /app/out /usr/share/nginx/html

# Copy konfigurasi nginx custom (untuk SPA routing)
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 3000

CMD ["nginx", "-g", "daemon off;"]
