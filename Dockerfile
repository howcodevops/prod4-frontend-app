# # ----------- 1. Builder Stage -----------
# FROM node:22-alpine AS builder

# # override npm / cross-spawn
# # RUN npm install -g npm@latest \
# #   && npm uninstall -g cross-spawn || true \
# #   && npm cache clean --force \
# #   && npm install -g cross-spawn@7.0.5

# WORKDIR /app

# ARG MONGODB_URI
# ENV MONGODB_URI=$MONGODB_URI

# ENV API_KEY="123456789abcdef" 

# COPY package*.json ./
# RUN npm ci

# COPY . .
# RUN npm run build

# # ----------- 2. Runner Stage -----------
# FROM node:22-alpine AS runner

# # RUN npm install -g npm@latest

# WORKDIR /app

# ARG MONGODB_URI
# ENV MONGODB_URI=$MONGODB_URI


# COPY --from=builder /app/package*.json ./
# RUN npm ci --omit=dev

# COPY --from=builder /app/.next ./.next
# COPY --from=builder /app/public ./public

# # ----------- Add non-root user -----------
# RUN addgroup --system nodegroup && adduser --system --ingroup nodegroup nodeuser
# RUN chown -R nodeuser:nodegroup /app
# USER nodeuser

# EXPOSE 3000
# CMD ["npm", "start"]
# 
# ----------- 2. Runner Stage -----------
FROM node:22-alpine AS runner

WORKDIR /app

ARG MONGODB_URI
ENV MONGODB_URI=$MONGODB_URI

# Propagate API_KEY from builder to runner stage
ARG API_KEY
ENV API_KEY=$API_KEY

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
