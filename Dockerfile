FROM node:20-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN yarn install 

# Copy application files
COPY . .

# Build admin panel
ENV NODE_ENV=production
RUN yarn run build

# Expose Strapi port
EXPOSE 1337

# Start Strapi
CMD ["yarn", "run", "start"]
