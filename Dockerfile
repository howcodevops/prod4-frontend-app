# ----------- 1. Builder Stage -----------
FROM node:18-alpine AS builder
WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

ENV API_KEY_TEST="super-secret-key-1234"

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:18-alpine AS runner
WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY --from=builder /app/package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

EXPOSE 3000
CMD ["npm", "start"]
