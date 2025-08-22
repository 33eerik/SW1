#!/bin/bash

# Create directory structure
echo "Creating directory structure..."
mkdir -p apps/api/src
mkdir -p apps/web/app
mkdir -p packages/config/eslint
mkdir -p packages/config/typescript
mkdir -p packages/db/prisma
mkdir -p packages/db/src
mkdir -p packages/ui/src
mkdir -p .github/workflows

# Create root files
echo "Creating root configuration files..."

# Create package.json
cat > package.json << 'EOF'
{
  "name": "scrapswift",
  "version": "1.0.0",
  "private": true,
  "workspaces": [
    "apps/*",
    "packages/*"
  ],
  "scripts": {
    "dev": "turbo run dev",
    "build": "turbo run build",
    "lint": "turbo run lint",
    "test": "turbo run test",
    "db:migrate": "pnpm --filter @scrapswift/db migrate",
    "db:generate": "pnpm --filter @scrapswift/db generate",
    "db:seed": "pnpm --filter @scrapswift/db seed",
    "format": "prettier --write \"**/*.{ts,tsx,js,jsx,json,md}\""
  },
  "devDependencies": {
    "@types/node": "^20.11.0",
    "eslint": "^8.56.0",
    "prettier": "^3.2.0",
    "turbo": "^2.0.0",
    "typescript": "^5.3.0"
  },
  "engines": {
    "node": ">=20.0.0",
    "pnpm": ">=9.0.0"
  },
  "packageManager": "pnpm@9.0.0"
}
EOF

# Create pnpm-workspace.yaml
cat > pnpm-workspace.yaml << 'EOF'
packages:
  - "apps/*"
  - "packages/*"
EOF

# Create turbo.json
cat > turbo.json << 'EOF'
{
  "$schema": "https://turbo.build/schema.json",
  "pipeline": {
    "build": {
      "dependsOn": ["^build"],
      "outputs": [".next/**", "dist/**"]
    },
    "dev": {
      "cache": false,
      "persistent": true
    },
    "lint": {
      "dependsOn": ["^lint"]
    },
    "test": {
      "dependsOn": ["^test"]
    }
  }
}
EOF

# Create .gitignore
cat > .gitignore << 'EOF'
# Dependencies
node_modules
.pnp
.pnp.js

# Testing
coverage

# Next.js
.next
out

# Production
build
dist

# Misc
.DS_Store
*.pem

# Debug
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.pnpm-debug.log*

# Local env files
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# Vercel
.vercel

# Turbo
.turbo

# Prisma
*.db
*.db-journal
migrations
EOF

# Create docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    container_name: scrapswift-postgres
    environment:
      POSTGRES_USER: scrapswift
      POSTGRES_PASSWORD: scrapswift
      POSTGRES_DB: scrapswift
    ports:
      - '5432:5432'
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ['CMD-SHELL', 'pg_isready -U scrapswift']
      interval: 10s
      timeout: 5s
      retries: 5

  minio:
    image: minio/minio:latest
    container_name: scrapswift-minio
    ports:
      - '9000:9000'
      - '9001:9001'
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin
    volumes:
      - minio_data:/data
    command: server /data --console-address ":9001"
    healthcheck:
      test: ['CMD', 'curl', '-f', 'http://localhost:9000/minio/health/live']
      interval: 30s
      timeout: 20s
      retries: 3

volumes:
  postgres_data:
  minio_data:
EOF

echo "✅ Setup script completed!"
echo ""
echo "Next steps:"
echo "1. Copy all file contents from the artifact above into their respective files"
echo "2. Run: git add ."
echo "3. Run: git commit -m 'Initial commit: Scrapswift monorepo scaffold'"
echo "4. Run: git push -u origin main"
echo "5. Run: pnpm install"
echo "6. Run: docker compose up -d"
echo "7. Run: cp apps/api/.env.example apps/api/.env"
echo "8. Run: pnpm db:generate && pnpm db:migrate && pnpm db:seed"
echo "9. Run: pnpm dev"
