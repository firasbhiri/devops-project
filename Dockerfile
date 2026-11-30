# syntax=docker/dockerfile:1
# Version de Node injectée par le pipeline (18 / 20 / 22) -> build parallèle par runtime
ARG NODE_VERSION=20

# ---------- Stage 1 : build & tests ----------
FROM node:${NODE_VERSION}-alpine AS build
WORKDIR /src
COPY package.json ./
RUN npm install --omit=dev --no-audit --no-fund
COPY app ./app
COPY test ./test
RUN npm test

# ---------- Stage 2 : image finale légère ----------
FROM node:${NODE_VERSION}-alpine AS runtime
ARG APP_VERSION=dev
ENV NODE_ENV=production APP_VERSION=${APP_VERSION} PORT=3000
WORKDIR /app
COPY --from=build /src/package.json ./
COPY --from=build /src/app ./app
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/health || exit 1
CMD ["node", "app/server.js"]
