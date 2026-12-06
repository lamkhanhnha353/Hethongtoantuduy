# syntax=docker/dockerfile:1

# ─────────────────────────────────────────────────────────────────────────────
# Build stage: build Vue SPA bằng Vite
# ─────────────────────────────────────────────────────────────────────────────
FROM node:24-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# VITE_* được nhúng vào bundle lúc build, không đọc được lúc runtime.
# Đổi giá trị => phải build lại image web.
ARG VITE_API_BASE_URL=http://localhost:5114
ARG VITE_IMPORT_WORKER_URL=
ARG VITE_GOOGLE_CLIENT_ID=
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL \
    VITE_IMPORT_WORKER_URL=$VITE_IMPORT_WORKER_URL \
    VITE_GOOGLE_CLIENT_ID=$VITE_GOOGLE_CLIENT_ID

RUN npm run build

# ─────────────────────────────────────────────────────────────────────────────
# Runtime stage: phục vụ file tĩnh bằng Nginx
# ─────────────────────────────────────────────────────────────────────────────
FROM nginx:1.29-alpine AS final

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -qO- http://127.0.0.1/ >/dev/null 2>&1 || exit 1
