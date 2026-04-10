# ===== Stage 1: Build the React app =====
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files first for better layer caching
COPY package*.json ./
RUN npm ci --only=production=false   # or yarn install / pnpm install

# Copy the rest of the code
COPY . .

# Build the app (for CRA it's "build", for Vite it's "build" too)
RUN npm run build

# ===== Stage 2: Serve with Nginx =====
FROM nginx:stable-alpine AS production

# Remove default nginx static files
RUN rm -rf /usr/share/nginx/html/*

# Copy built React files from builder stage
# For Create React App → use /app/build
# For Vite → use /app/dist
COPY --from=builder /app/dist /usr/share/nginx/html

# Optional: Copy custom nginx config for SPA routing
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# Start Nginx in foreground
CMD ["nginx", "-g", "daemon off;"]