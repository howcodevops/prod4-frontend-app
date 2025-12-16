# ----------- 1. Builder Stage -----------
FROM node:22-alpine AS builder


WORKDIR /app

# Install dependencies
COPY package*.json ./
RUN npm ci

# Copy app code and build
COPY . .
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:22-alpine AS runner

# RUN npm install -g npm@latest

WORKDIR /app

# Copy standalone runtime (includes prod deps)
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/public ./public

# ----------- Add non-root user -----------
RUN addgroup --system nodegroup \
    && adduser --system --ingroup nodegroup nodeuser \
    && chown -R nodeuser:nodegroup /app

USER nodeuser

EXPOSE 3000
CMD ["node", "server.js"]
