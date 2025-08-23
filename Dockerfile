# ----------- 1. Builder Stage -----------
FROM node:18-alpine AS builder

WORKDIR /app

# Build-time argument for MongoDB URI
ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:18-alpine AS runner

WORKDIR /app

# Runtime environment variable
ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY --from=builder /app/package*.json ./
RUN npm ci --production

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

EXPOSE 3000
CMD ["npm", "start"]
