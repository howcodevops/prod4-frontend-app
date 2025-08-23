# ----------- 1. Builder Stage -----------
FROM node:18-alpine AS builder

WORKDIR /app

# Build-time argument for MongoDB URI
ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

# Install deps first (better caching)
COPY package*.json ./
RUN npm ci

# Copy app source
COPY . .

# Build the app
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:18-alpine AS runner

WORKDIR /app

# Runtime environment variable (injected at container run time if needed)
ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

# Copy only what’s needed
COPY --from=builder /app/package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public

EXPOSE 3000
CMD ["npm", "start"]
