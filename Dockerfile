# ----------- 1. Builder Stage -----------
FROM node:18.19.3-alpine AS builder

# RUN npm install -g npm@latest

WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:18.19.3-alpine AS runner

# RUN npm install -g npm@latest

WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY --from=builder /app/package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

# ----------- Add non-root user -----------
RUN addgroup --system nodegroup && adduser --system --ingroup nodegroup nodeuser
RUN chown -R nodeuser:nodegroup /app
USER nodeuser

EXPOSE 3000
CMD ["npm", "start"]
