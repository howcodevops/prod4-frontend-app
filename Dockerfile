# ----------- 1. Builder Stage -----------
FROM node:18-alpine AS builder

# Set working dir
WORKDIR /app

# Install dependencies (including dev)
COPY package*.json ./
RUN npm ci

# Copy app source
COPY . .

# Build Next.js app
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:18-alpine AS runner

WORKDIR /app

# Copy only production dependencies
COPY --from=builder /app/package*.json ./
RUN npm ci --production

# Copy build output and public files
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

# Expose port
EXPOSE 3000

# Start Next.js in production
CMD ["npm", "start"]
