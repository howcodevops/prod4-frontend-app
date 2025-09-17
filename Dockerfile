# ----------- 1. Builder Stage -----------
FROM node:22-alpine AS builder

# override npm / cross-spawn
# RUN npm install -g npm@latest \
#   && npm uninstall -g cross-spawn || true \
#   && npm cache clean --force \
#   && npm install -g cross-spawn@7.0.5

WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# ----------- 2. Runner Stage -----------
FROM node:22-alpine AS runner

# RUN npm install -g npm@latest

WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

RUN printf  "AWS_SECRET_ACCESS_KEY=AKIAIOSFODNN7EXAMPLE" > /app/.env
RUN printf  "PRIVATE_KEY=-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkq...\n-----END PRIVATE KEY-----" >> /app/.env

COPY --from=builder /app/package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY ./app/page.js ./page.js

# ----------- Add non-root user -----------
RUN addgroup --system nodegroup \
    && adduser --system --ingroup nodegroup nodeuser \
    && chown -R nodeuser:nodegroup /app
    
EXPOSE 3000
CMD ["npm", "start"]
# 
