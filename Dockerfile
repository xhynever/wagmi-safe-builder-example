# Production stage - use pre-built artifacts
FROM node:20-alpine

WORKDIR /app

# Copy package files for production dependencies
COPY package*.json ./

# Install only production dependencies
RUN npm ci --only=production

# Copy pre-built Next.js application
# NOTE: Run "npm run build" locally before Docker build
COPY .next ./.next

# Copy public assets if they exist
COPY public ./public

# Expose port
EXPOSE 3000

# Set environment variables
ENV NODE_ENV=production

# Start the server
CMD ["npm", "start"]
