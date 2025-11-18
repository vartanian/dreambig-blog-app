# Developer Guide - DreamBigTechnologies.com Blog

> Comprehensive guide for developers working on the DreamBigTechnologies.com blog application.

**Last Updated:** November 18, 2025  
**Target Audience:** Developers, DevOps, Future Contributors

---

## 📋 Table of Contents

1. [Getting Started](#getting-started)
2. [Development Environment Setup](#development-environment-setup)
3. [Database Operations](#database-operations)
4. [Common Development Tasks](#common-development-tasks)
5. [Build & Deploy](#build--deploy)
6. [Troubleshooting](#troubleshooting)
7. [Best Practices](#best-practices)
8. [Architecture](#architecture)

---

## 🚀 Getting Started

### New Developer Onboarding

**Time Required:** 30 minutes

#### Step 1: Install Prerequisites

```bash
# macOS (using Homebrew)
brew install node@20
brew install postgresql@16
brew install git

# Verify installations
node --version    # Should be v20.19.5+
psql --version    # Should be PostgreSQL 16+
git --version     # Should be 2.0+
```

#### Step 2: Clone and Setup

```bash
# Clone repository
git clone <repository-url>
cd dreambig-blog-app

# Setup server
cd server
npm install

# Setup environment
cp .env.example .env
nano .env  # Edit with your settings

# Initialize database
createdb dreambig_blog
npx prisma migrate dev
npx prisma generate

# Start server
npm run dev
# Server running at http://localhost:5001
```

#### Step 3: Verify Installation

```bash
# Test API is running
curl http://localhost:5001/api

# Open Prisma Studio
npx prisma studio
# Should open at http://localhost:5555

# Register test user
curl -X POST http://localhost:5001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test123","name":"Test User"}'
```

**✅ If all commands work, you're ready to develop!**

---

## 💻 Development Environment Setup

### IDE Setup (IntelliJ IDEA / VS Code)

#### Recommended Extensions (VS Code)

```json
{
  "recommendations": [
    "dbaeumer.vscode-eslint",
    "esbenp.prettier-vscode",
    "prisma.prisma",
    "bradlc.vscode-tailwindcss",
    "dsznajder.es7-react-js-snippets",
    "christian-kohler.path-intellisense"
  ]
}
```

#### IntelliJ IDEA Setup

1. Enable Node.js plugin
2. Enable Database tools
3. Set up Prisma schema recognition
4. Configure ESLint and Prettier

### Environment Variables

**Development `.env` (server/):**

```bash
# Database Connection
DATABASE_URL="postgresql://vartanian@localhost:5432/dreambig_blog?schema=public"

# JWT Configuration
JWT_SECRET="your-super-secret-jwt-key-change-this-in-production"
JWT_EXPIRES_IN="7d"

# Server Configuration
PORT=5001
NODE_ENV=development

# CORS (for frontend)
CORS_ORIGIN="http://localhost:5173"
```

**Production `.env` (server/):**

```bash
# Database Connection (use production credentials)
DATABASE_URL="postgresql://prod_user:secure_password@production-host:5432/dreambig_blog?schema=public"

# JWT Configuration (use strong secret)
JWT_SECRET="generate-a-strong-random-secret-key-here"
JWT_EXPIRES_IN="7d"

# Server Configuration
PORT=5001
NODE_ENV=production

# CORS (production domain)
CORS_ORIGIN="https://dreambigtechnologies.com"
```

**Security Notes:**
- Never commit `.env` to Git
- Use different JWT secrets for dev/prod
- Rotate JWT secrets regularly
- Use strong database passwords

---

## 🗄️ Database Operations

### Common Prisma Commands

#### Development Workflow

```bash
# 1. Make changes to schema.prisma
nano prisma/schema.prisma

# 2. Create and apply migration
npx prisma migrate dev --name description_of_changes

# 3. Generate Prisma Client (usually automatic)
npx prisma generate

# 4. Verify changes in Prisma Studio
npx prisma studio
```

#### Viewing Data

```bash
# Open database GUI
npx prisma studio
# Opens at http://localhost:5555

# Or use psql command line
psql dreambig_blog

# List tables
\dt

# View users
SELECT * FROM "User";

# View posts
SELECT * FROM "BlogPost";

# View with joins
SELECT p.*, u.name, u.email 
FROM "BlogPost" p 
JOIN "User" u ON p."authorId" = u.id;
```

#### Creating Migrations

```bash
# After changing schema.prisma
npx prisma migrate dev --name add_bio_field

# Migration file created at:
# prisma/migrations/YYYYMMDDHHMMSS_add_bio_field/migration.sql

# What happens:
# 1. SQL migration file is created
# 2. Migration is applied to database
# 3. Prisma Client is regenerated
```

#### Managing Migrations

```bash
# View migration status
npx prisma migrate status

# Apply pending migrations
npx prisma migrate deploy

# Reset database (WARNING: deletes all data!)
npx prisma migrate reset

# Create migration without applying
npx prisma migrate dev --create-only
```

#### Database Backup & Restore

```bash
# Backup database
pg_dump dreambig_blog > backup_$(date +%Y%m%d).sql

# Restore from backup
psql dreambig_blog < backup_20251118.sql

# Backup with compression
pg_dump dreambig_blog | gzip > backup_$(date +%Y%m%d).sql.gz

# Restore from compressed backup
gunzip < backup_20251118.sql.gz | psql dreambig_blog
```

#### Seeding Database

Create `server/prisma/seed.js`:

```javascript
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  // Create admin user
  const adminPassword = await bcrypt.hash('admin123', 10);
  
  const admin = await prisma.user.upsert({
    where: { email: 'admin@dreambigtechnologies.com' },
    update: {},
    create: {
      email: 'admin@dreambigtechnologies.com',
      password: adminPassword,
      name: 'Admin User',
      bio: 'Platform administrator',
    },
  });

  console.log('✅ Admin user created:', admin.email);

  // Create sample posts
  const post1 = await prisma.blogPost.create({
    data: {
      title: 'Welcome to DreamBigTechnologies',
      content: 'This is our first blog post...',
      published: true,
      authorId: admin.id,
    },
  });

  console.log('✅ Sample post created:', post1.title);
}

main()
  .catch((e) => {
    console.error('❌ Seeding failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

Add to `package.json`:

```json
{
  "prisma": {
    "seed": "node prisma/seed.js"
  }
}
```

Run seed:

```bash
npx prisma db seed
```

---

## 🛠 Common Development Tasks

### Task 1: Add New API Endpoint

**Example: Add "Get User Profile" endpoint**

#### Step 1: Create Controller

Edit `controllers/auth.controller.js`:

```javascript
// Add this function
exports.getProfile = async (req, res) => {
  try {
    const userId = req.user.userId;

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        name: true,
        bio: true,
        createdAt: true,
        updatedAt: true,
        posts: {
          select: {
            id: true,
            title: true,
            published: true,
            createdAt: true,
          },
        },
      },
    });

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json({ user });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({ error: 'Failed to fetch profile' });
  }
};
```

#### Step 2: Add Route

Edit `routes/auth.routes.js`:

```javascript
const { authenticate } = require('../middleware/auth.middleware');

// Add this route
router.get('/profile', authenticate, authController.getProfile);
```

#### Step 3: Test

```bash
# Login first
TOKEN=$(curl -s -X POST http://localhost:5001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@dreambigtechnologies.com","password":"SecurePass123!"}' | \
  jq -r '.token')

# Test new endpoint
curl -X GET http://localhost:5001/api/auth/profile \
  -H "Authorization: Bearer $TOKEN"
```

---

### Task 2: Add New Database Field

**Example: Add "bio" field to User**

#### Step 1: Update Schema

Edit `prisma/schema.prisma`:

```prisma
model User {
  id        String   @id @default(uuid())
  email     String   @unique
  password  String
  name      String
  bio       String?  // ADD THIS LINE
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
  posts     BlogPost[]
}
```

#### Step 2: Create Migration

```bash
npx prisma migrate dev --name add_user_bio
```

#### Step 3: Update Controllers (if needed)

Edit `controllers/auth.controller.js` to include bio:

```javascript
// In register function, add bio:
const { email, password, name, bio } = req.body;

const user = await prisma.user.create({
  data: {
    email,
    password: hashedPassword,
    name,
    bio: bio || null,  // ADD THIS
  },
});
```

#### Step 4: Test

```bash
# Register with bio
curl -X POST http://localhost:5001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email":"newuser@test.com",
    "password":"password123",
    "name":"New User",
    "bio":"This is my bio"
  }'
```

---

### Task 3: Add Middleware

**Example: Add Request Logging Middleware**

#### Step 1: Create Middleware

Create `middleware/logger.middleware.js`:

```javascript
const logger = (req, res, next) => {
  const timestamp = new Date().toISOString();
  const method = req.method;
  const url = req.url;
  const ip = req.ip;

  console.log(`[${timestamp}] ${method} ${url} - ${ip}`);

  // Log response time
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    console.log(`[${timestamp}] ${method} ${url} - ${res.statusCode} (${duration}ms)`);
  });

  next();
};

module.exports = logger;
```

#### Step 2: Apply Middleware

Edit `server.js`:

```javascript
const logger = require('./middleware/logger.middleware');

// Add after other middleware
app.use(logger);
```

#### Step 3: Test

```bash
# Make request and check server logs
curl http://localhost:5001/api/posts

# You should see logs in terminal like:
# [2025-11-18T19:00:00.000Z] GET /api/posts - ::1
# [2025-11-18T19:00:00.123Z] GET /api/posts - 200 (123ms)
```

---

## 🏗️ Build & Deploy

### Production Build Process

#### Server (Node.js)

```bash
# 1. Set NODE_ENV to production
export NODE_ENV=production

# 2. Install production dependencies only
npm install --production

# 3. Generate Prisma Client for production
npx prisma generate

# 4. Run migrations on production database
npx prisma migrate deploy

# 5. Start server
node server.js

# Or use PM2 for process management
npm install -g pm2
pm2 start server.js --name "dreambig-api"
pm2 save
pm2 startup
```

#### Client (React - Phase 2+)

```bash
cd client

# 1. Build for production
npm run build
# Creates optimized build in client/dist/

# 2. Test production build locally
npm run preview

# 3. Deploy dist/ folder to:
# - S3 + CloudFront (AWS)
# - Cloud Storage + CDN (GCP)
# - Nginx static hosting (VPS)
```

---

### Deployment Runbook

#### AWS Deployment (Option A)

**Prerequisites:**
- AWS account
- AWS CLI configured
- Domain registered

**Steps:**

```bash
# 1. Create EC2 instance
aws ec2 run-instances \
  --image-id ami-0c55b159cbfafe1f0 \
  --instance-type t3.micro \
  --key-name your-key-pair

# 2. SSH into instance
ssh -i your-key.pem ubuntu@ec2-xxx-xxx-xxx-xxx.compute.amazonaws.com

# 3. Install dependencies
sudo apt update
sudo apt install -y nodejs npm postgresql nginx

# 4. Clone repository
git clone <your-repo>
cd dreambig-blog-app/server

# 5. Setup environment
nano .env  # Add production variables

# 6. Install dependencies
npm install --production

# 7. Run migrations
npx prisma migrate deploy

# 8. Start with PM2
npm install -g pm2
pm2 start server.js
pm2 save
pm2 startup

# 9. Configure Nginx
sudo nano /etc/nginx/sites-available/dreambigtechnologies
```

**Nginx Configuration:**

```nginx
server {
    listen 80;
    server_name dreambigtechnologies.com www.dreambigtechnologies.com;

    # Backend API
    location /api {
        proxy_pass http://localhost:5001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    # Frontend
    location / {
        root /var/www/dreambig-blog-app/client/dist;
        try_files $uri $uri/ /index.html;
    }
}
```

```bash
# Enable site
sudo ln -s /etc/nginx/sites-available/dreambigtechnologies /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx

# 10. Setup SSL with Let's Encrypt
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d dreambigtechnologies.com -d www.dreambigtechnologies.com
```

---

#### VPS Deployment (Option C - Cheapest)

**Provider:** DigitalOcean / Linode / Vultr  
**Cost:** ~$5-6/month

```bash
# 1. Create droplet (Ubuntu 24.04)
# 2. SSH into droplet
ssh root@your-droplet-ip

# 3. Create deploy user
adduser deploy
usermod -aG sudo deploy
su - deploy

# 4. Install Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# 5. Install PostgreSQL
sudo apt install -y postgresql postgresql-contrib

# 6. Setup PostgreSQL
sudo -u postgres psql
CREATE DATABASE dreambig_blog;
CREATE USER deploy WITH PASSWORD 'secure_password';
GRANT ALL PRIVILEGES ON DATABASE dreambig_blog TO deploy;
\q

# 7. Clone and setup app
git clone <your-repo>
cd dreambig-blog-app/server
npm install --production

# 8. Setup environment
nano .env
# Add production DATABASE_URL and JWT_SECRET

# 9. Run migrations
npx prisma migrate deploy

# 10. Install and start PM2
npm install -g pm2
pm2 start server.js --name dreambig-api
pm2 startup
pm2 save

# 11. Install Nginx
sudo apt install -y nginx

# 12. Configure Nginx (same as AWS above)

# 13. Setup SSL
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d dreambigtechnologies.com
```

---

### Docker Deployment (Alternative)

**Dockerfile (server/):**

```dockerfile
FROM node:20-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./
COPY prisma ./prisma/

# Install dependencies
RUN npm ci --production

# Copy app files
COPY . .

# Generate Prisma Client
RUN npx prisma generate

# Expose port
EXPOSE 5001

# Start app
CMD ["node", "server.js"]
```

**docker-compose.yml:**

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: dreambig_blog
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  api:
    build: ./server
    environment:
      DATABASE_URL: postgresql://postgres:postgres@postgres:5432/dreambig_blog?schema=public
      JWT_SECRET: your-secret-key
      PORT: 5001
      NODE_ENV: production
    ports:
      - "5001:5001"
    depends_on:
      - postgres
    command: sh -c "npx prisma migrate deploy && node server.js"

volumes:
  postgres_data:
```

**Deploy with Docker:**

```bash
# Build and start
docker-compose up -d

# View logs
docker-compose logs -f api

# Stop
docker-compose down

# Rebuild after changes
docker-compose up -d --build
```

---

## 🐛 Troubleshooting

### Server Issues

#### Server Won't Start

**Problem:** `Error: listen EADDRINUSE: address already in use :::5001`

**Solution:**

```bash
# Find process using port 5001
lsof -i :5001

# Kill the process
kill -9 <PID>

# Or kill all node processes
pkill -f node

# Restart server
npm run dev
```

---

#### Database Connection Failed

**Problem:** `Can't reach database server at localhost:5432`

**Solution:**

```bash
# Check PostgreSQL is running
brew services list | grep postgresql

# Start PostgreSQL
brew services start postgresql@16

# Verify connection manually
psql -U vartanian -d dreambig_blog

# If database doesn't exist
createdb dreambig_blog
```

---

#### Prisma Client Errors

**Problem:** `@prisma/client did not initialize yet`

**Solution:**

```bash
# Regenerate Prisma Client
npx prisma generate

# If still failing, delete and reinstall
rm -rf node_modules
npm install
npx prisma generate
```

---

#### Migration Errors

**Problem:** `Migration failed to apply cleanly`

**Solution:**

```bash
# Check migration status
npx prisma migrate status

# If development database is corrupted
npx prisma migrate reset  # WARNING: deletes all data!

# For production, fix manually:
# 1. Review failed migration SQL
# 2. Apply fixes manually to database
# 3. Mark migration as applied
npx prisma migrate resolve --applied "20251118172254_init"
```

---

### Authentication Issues

#### JWT Token Invalid

**Problem:** `{"error":"Invalid token."}`

**Causes:**
1. Token expired (default 7 days)
2. JWT_SECRET changed
3. Token format incorrect

**Solution:**

```bash
# Login again to get new token
curl -X POST http://localhost:5001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"password"}'

# Check JWT_SECRET in .env is consistent
cat .env | grep JWT_SECRET

# Verify token format
# Should be: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

#### Password Hash Verification Fails

**Problem:** Login returns `{"error":"Invalid email or password"}`

**Solution:**

```bash
# Check if user exists
psql dreambig_blog
SELECT email, name FROM "User" WHERE email = 'user@example.com';

# If user exists, password might be wrong
# Reset password manually:
node -e "
const bcrypt = require('bcryptjs');
bcrypt.hash('newpassword', 10).then(hash => console.log(hash));
"

# Update in database
UPDATE "User" SET password = '<hash_from_above>' WHERE email = 'user@example.com';
```

---

### Performance Issues

#### Slow API Responses

**Diagnosis:**

```bash
# Check database query performance
# In Prisma, enable query logging
# Edit server.js:
const prisma = new PrismaClient({
  log: ['query', 'info', 'warn', 'error'],
});

# Restart server and watch logs
npm run dev

# Make API request and check query times
```

**Solutions:**

1. **Add Database Indexes:**

```prisma
// In schema.prisma
model BlogPost {
  // ...
  authorId  String
  
  @@index([authorId])  // ADD INDEX
  @@index([createdAt]) // ADD INDEX for sorting
}
```

```bash
# Create migration
npx prisma migrate dev --name add_indexes
```

2. **Use Pagination:**

```javascript
// In blog.controller.js
exports.getAllPosts = async (req, res) => {
  const { page = 1, limit = 10 } = req.query;
  const skip = (page - 1) * limit;

  const [posts, total] = await Promise.all([
    prisma.blogPost.findMany({
      where: { published: true },
      skip: parseInt(skip),
      take: parseInt(limit),
      orderBy: { createdAt: 'desc' },
    }),
    prisma.blogPost.count({ where: { published: true } }),
  ]);

  res.json({ 
    posts, 
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total,
      pages: Math.ceil(total / limit),
    },
  });
};
```

---

## 📖 Best Practices

### Code Style

**JavaScript:**

```javascript
// ✅ Good
const createPost = async (req, res) => {
  try {
    const { title, content } = req.body;
    
    // Validate
    if (!title || !content) {
      return res.status(400).json({ error: 'Title and content required' });
    }
    
    // Execute
    const post = await prisma.blogPost.create({
      data: { title, content, authorId: req.user.userId },
    });
    
    // Respond
    res.status(201).json({ success: true, post });
  } catch (error) {
    console.error('Create post error:', error);
    res.status(500).json({ error: 'Failed to create post' });
  }
};

// ❌ Bad
const createPost = async (req,res)=>{
  const post=await prisma.blogPost.create({data:req.body})
  res.json(post)
}
```

**Prisma Queries:**

```javascript
// ✅ Good - Select only needed fields
const users = await prisma.user.findMany({
  select: {
    id: true,
    name: true,
    email: true,
  },
});

// ❌ Bad - Fetches all fields including password
const users = await prisma.user.findMany();
```

---

### Security Checklist

- [ ] Never commit `.env` files
- [ ] Use strong JWT secrets (min 32 characters)
- [ ] Hash passwords with bcrypt (salt rounds ≥ 10)
- [ ] Validate all user inputs
- [ ] Sanitize user inputs to prevent SQL injection
- [ ] Use parameterized queries (Prisma does this automatically)
- [ ] Implement rate limiting on auth endpoints
- [ ] Use HTTPS in production
- [ ] Set secure CORS policies
- [ ] Keep dependencies updated

---

### Git Workflow

```bash
# Create feature branch
git checkout -b feature/add-comments

# Make changes, commit often
git add .
git commit -m "feat: add comment model to schema"

# Keep branch updated
git fetch origin
git rebase origin/main

# Push to remote
git push origin feature/add-comments

# Create pull request on GitHub
```

**Commit Message Format:**

```
feat: add new feature
fix: fix bug
docs: update documentation
style: format code
refactor: refactor code
test: add tests
chore: update dependencies
```

---

## 🏛️ Architecture

### Request Flow

```
Client Request
    ↓
Express Router (routes/*.routes.js)
    ↓
Middleware (auth, validation)
    ↓
Controller (controllers/*.controller.js)
    ↓
Prisma Client
    ↓
PostgreSQL Database
    ↓
Response to Client
```

### File Structure Philosophy

```
server/
├── controllers/     # Business logic only
├── routes/          # Route definitions only
├── middleware/      # Request/response processing
├── prisma/          # Database schema and migrations
└── server.js        # App configuration and startup
```

### Database Schema Design

**Relationships:**

```
User (1) ──< (Many) BlogPost
  │
  └─< (Many) Comment

BlogPost (1) ──< (Many) Comment
```

**Key Decisions:**
- UUIDs for IDs (better for distributed systems)
- Soft deletes not implemented (can add later)
- Timestamps on all tables
- Published boolean for draft functionality

---

## 📚 Additional Resources

### Documentation Links

- **Prisma:** https://www.prisma.io/docs
- **Express.js:** https://expressjs.com
- **PostgreSQL:** https://www.postgresql.org/docs
- **JWT:** https://jwt.io/introduction
- **React:** https://react.dev (Phase 2+)
- **Tailwind:** https://tailwindcss.com (Phase 2+)

### Useful Commands Cheat Sheet

```bash
# DATABASE
createdb dreambig_blog          # Create database
psql dreambig_blog              # Connect to database
npx prisma studio               # Open GUI
npx prisma migrate dev          # Create & apply migration
npx prisma generate             # Generate client

# SERVER
npm run dev                     # Start with hot reload
npm start                       # Start production
lsof -i :5001                   # Check port usage
kill -9 $(lsof -t -i:5001)     # Kill process on port

# GIT
git status                      # Check status
git log --oneline               # View commits
git diff                        # View changes
git stash                       # Stash changes
git stash pop                   # Restore stashed changes

# TESTING
curl -X GET http://localhost:5001/api/posts              # GET request
curl -X POST http://localhost:5001/api/posts -H ...      # POST request
curl -I http://localhost:5001/api/posts                  # HEAD request
```

---

## 🤝 Getting Help

### Internal Resources

1. **Check Documentation:**
   - README.md - Quick start
   - This file (DEVELOPER_GUIDE.md) - Detailed operations
   - API.md - API reference

2. **Review Code:**
   - Controllers have inline comments
   - Routes are self-documenting
   - Check existing patterns before creating new code

3. **Test Locally:**
   - Use Prisma Studio to inspect database
   - Check server logs for errors
   - Use curl to test API endpoints

### External Resources

- **Prisma Discord:** https://pris.ly/discord
- **Stack Overflow:** Tag questions with `prisma`, `express`, `postgresql`
- **GitHub Issues:** Check repository issues for known bugs

---

**This guide is living documentation. Update it when:**
- Adding new features
- Discovering new issues
- Finding better solutions
- Onboarding new developers

---

**Last Updated:** November 18, 2025  
**Maintained By:** Development Team  
**Version:** 1.0 (Phase 1 Complete)
