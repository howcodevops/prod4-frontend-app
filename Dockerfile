# ----------- 1. Builder Stage -----------
FROM node:18-alpine AS builder
WORKDIR /app

# ⚠ Using root user explicitly (bad practice)
USER root

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY package*.json ./
RUN npm ci

COPY . .
# ⚠ No caching of node_modules (will trigger DL3006)
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:18-alpine AS runner
WORKDIR /app

# ⚠ No non-root user (Hadolint may warn)
# USER root   # can also comment out to trigger warning about missing user

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY --from=builder /app/package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

# ⚠ Missing HEALTHCHECK
EXPOSE 3000
CMD ["npm", "start"]
