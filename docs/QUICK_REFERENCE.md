# Developer Quick Reference - DreamBigTechnologies.com Blog

> Essential commands and operations for daily development work.

**Print this and keep at your desk!** 📌

---

## 🚀 DAILY WORKFLOW

### Start Your Day
```bash
# Navigate to project
cd ~/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app

# Check everything is healthy
make health

# Start development server
make start
```

### During Development
```bash
# View/edit database
make db-studio

# Test your changes
make test-api

# View logs
make logs
```

### End Your Day
```bash
# Backup database
make db-backup

# Commit your work
git add .
git commit -m "feat: description"
git push
```

---

## 📋 ALL MAKE COMMANDS

### Development
```bash
make help           # Show all available commands
make start          # Start development server (port 5001)
make stop           # Stop all servers
make restart        # Restart development server
make logs           # View server logs
make status         # Check system status
```

### Database Operations
```bash
make db-migrate     # Create new migration (will prompt for name)
make db-reset       # Reset database (⚠️  DELETES ALL DATA)
make db-studio      # Open Prisma Studio (http://localhost:5555)
make db-seed        # Seed with sample data
make db-backup      # Backup database to backups/database/
make db-restore     # Restore from backup (will prompt)
```

### Testing
```bash
make health         # Check all systems
make test           # Run all tests
make test-api       # Test all 13 API endpoints
```

### Build (Phase 2+)
```bash
make build          # Build for production
make build-server   # Build server only
make build-client   # Build client only
```

### Deployment (Phase 5)
```bash
make deploy-prepare # Run pre-deployment checks
make deploy         # Deploy to production
make deploy-rollback # Rollback deployment
```

---

## 🗄️ DATABASE OPERATIONS

### Prisma Commands (Alternative to make)
```bash
cd server

# View data
npx prisma studio

# Create migration
npx prisma migrate dev --name add_new_field

# Generate Prisma Client
npx prisma generate

# Check migration status
npx prisma migrate status

# Deploy migrations (production)
npx prisma migrate deploy
```

### PostgreSQL Commands
```bash
# Connect to database
psql dreambig_blog

# Inside psql:
\dt              # List tables
\d "User"        # Describe User table
\q               # Quit

# Backup (manual)
pg_dump dreambig_blog > backup.sql

# Restore (manual)
psql dreambig_blog < backup.sql
```

---

## 🧪 TESTING

### Quick Tests
```bash
# Test everything
make health && make test-api

# Test specific endpoint manually
curl http://localhost:5001/api

# Test with authentication
TOKEN="your-jwt-token"
curl http://localhost:5001/api/posts/my/posts \
  -H "Authorization: Bearer $TOKEN"
```

### Get Authentication Token
```bash
# Login and save token
curl -X POST http://localhost:5001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@dreambigtechnologies.com","password":"AdminPass123!"}' \
  | jq -r '.token'
```

---

## 🔧 TROUBLESHOOTING

### Server Won't Start
```bash
# Check if port is in use
lsof -i :5001

# Kill process on port
kill -9 $(lsof -t -i:5001)

# Restart
make restart
```

### Database Issues
```bash
# Check PostgreSQL is running
brew services list | grep postgresql

# Start PostgreSQL
brew services start postgresql@16

# Check database exists
psql -l | grep dreambig_blog

# Create if missing
createdb dreambig_blog
```

### Prisma Issues
```bash
# Regenerate Prisma Client
cd server && npx prisma generate

# Reset if corrupted (⚠️  deletes data)
make db-reset
```

### Health Check Fails
```bash
# Run detailed health check
make health

# Start missing services
brew services start postgresql@16
make start
```

---

## 📁 IMPORTANT FILE LOCATIONS

```
Project Root: ~/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app/

Key Files:
├── Makefile                    # All make commands
├── README.md                   # Project overview
│
├── scripts/                    # Operational scripts
│   ├── health-check.sh        # Health verification
│   ├── test-api.sh            # API testing
│   ├── backup-database.sh     # Database backup
│   ├── deploy-prepare.sh      # Pre-deployment checks
│   └── deploy.sh              # Production deployment
│
├── docs/                       # Documentation
│   ├── QUICK_REFERENCE.md     # This file
│   ├── OPERATIONAL_RUNBOOK.md # Complete procedures
│   ├── DEVELOPER_GUIDE.md     # Detailed guide
│   ├── API.md                 # API documentation
│   └── DEPLOYMENT.md          # Deployment guide (Phase 5)
│
├── server/
│   ├── .env                   # Environment variables
│   ├── server.js              # Main server file
│   ├── controllers/           # Business logic
│   ├── routes/                # API routes
│   ├── middleware/            # Auth, validation
│   └── prisma/
│       ├── schema.prisma      # Database schema
│       ├── seed.js            # Database seeding
│       └── migrations/        # Migration history
│
└── backups/                    # Database backups
    └── database/              # .sql.gz files
```

---

## 🔑 ENVIRONMENT VARIABLES

**Location:** `server/.env`

```bash
# View current settings
cat server/.env

# Required variables:
DATABASE_URL="postgresql://vartanian@localhost:5432/dreambig_blog?schema=public"
JWT_SECRET="your-super-secret-jwt-key-change-this-in-production"
PORT=5001
NODE_ENV=development
```

---

## 📊 COMMON WORKFLOWS

### Creating New Feature
```bash
# 1. Create feature branch
git checkout -b feature/my-feature

# 2. Make changes to code
# ... edit files ...

# 3. Create migration if schema changed
make db-migrate
# Enter name: add_new_field

# 4. Test changes
make test-api

# 5. Backup before major changes
make db-backup

# 6. Commit and push
git add .
git commit -m "feat: add new feature"
git push origin feature/my-feature
```

### Adding Database Field
```bash
# 1. Edit schema
nano server/prisma/schema.prisma
# Add field: avatar String?

# 2. Create migration
make db-migrate
# Name: add_user_avatar

# 3. Verify in Prisma Studio
make db-studio

# 4. Test API still works
make test-api

# 5. Commit changes
git add server/prisma/
git commit -m "feat: add user avatar field"
```

### Testing After Changes
```bash
# Quick test
make test-api

# Full verification
make health && make test-api

# View database
make db-studio
```

---

## 🎯 QUICK COMMANDS FOR DAILY USE

```bash
# Morning routine
cd ~/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app
make health
make start

# Work on features...

# Test
make test-api

# End of day
make db-backup
git commit && push
```

---

## 📞 URLs & PORTS

- **API:** http://localhost:5001/api
- **Prisma Studio:** http://localhost:5555
- **Frontend (Phase 2+):** http://localhost:5173

---

## 🔢 STATUS CODES

- **200** OK - Success
- **201** Created - Resource created
- **400** Bad Request - Invalid input
- **401** Unauthorized - Auth required
- **403** Forbidden - No permission
- **404** Not Found - Resource doesn't exist
- **500** Server Error - Something broke

---

## 💾 BACKUP SCHEDULE

**Manual:**
- Before all migrations
- Before major changes
- Before deployments

**Automated (Production):**
- Daily at 2 AM
- 30-day retention

**Create backup:**
```bash
make db-backup
```

**Backups stored in:**
```bash
backups/database/dreambig_blog_YYYYMMDD_HHMMSS.sql.gz
```

---

## 🎨 SAMPLE DATA (After Seeding)

**Login Credentials:**
- Admin: `admin@dreambigtechnologies.com` / `AdminPass123!`
- User: `john@example.com` / `User123!`

**Database Contents:**
- 2 users (admin + john)
- 4 blog posts (3 published, 1 draft)

**Seed command:**
```bash
make db-seed
```

---

## ⚡ PRO TIPS

### Create Aliases
```bash
# Add to ~/.zshrc
alias blog="cd ~/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app"
alias blog-start="blog && make start"
alias blog-test="blog && make test-api"
alias blog-health="blog && make health"

# Then just use:
blog-start
blog-test
```

### Quick Token Extraction
```bash
# Login and save token to variable
TOKEN=$(curl -s -X POST http://localhost:5001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@dreambigtechnologies.com","password":"AdminPass123!"}' | \
  jq -r '.token')

# Use token
curl http://localhost:5001/api/posts/my/posts \
  -H "Authorization: Bearer $TOKEN"
```

### Watch Logs in Real-Time
```bash
# Server logs
make logs

# Or with PM2 (production)
pm2 logs dreambig-api
```

---

## 📚 MORE DOCUMENTATION

**Need more details?**
- Full procedures → `docs/OPERATIONAL_RUNBOOK.md`
- Developer guide → `docs/DEVELOPER_GUIDE.md`
- API reference → `docs/API.md`
- Deployment → `docs/DEPLOYMENT.md`

---

## 🆘 EMERGENCY PROCEDURES

### Site Down
```bash
ssh deploy@server
pm2 restart dreambig-api
pm2 logs dreambig-api
```

### Database Corrupted
```bash
# Restore from backup
gunzip < backups/database/latest.sql.gz | psql dreambig_blog
make restart
```

### Rollback Deployment
```bash
make deploy-rollback
```

---

## ✅ DAILY CHECKLIST

**Morning:**
- [ ] `make health` - all systems operational
- [ ] `make start` - server running
- [ ] Git branch is correct

**During Work:**
- [ ] Test after changes: `make test-api`
- [ ] Commit frequently

**End of Day:**
- [ ] `make test-api` - all tests pass
- [ ] `make db-backup` - database backed up
- [ ] Git committed and pushed
- [ ] No uncommitted changes

---

**Keep this reference handy!** 📌  
**Last Updated:** November 18, 2025

---

## 🎯 MOST USED COMMANDS (TOP 10)

1. `make start` - Start development
2. `make health` - Check systems
3. `make test-api` - Test everything
4. `make db-studio` - View database
5. `make db-backup` - Backup database
6. `make db-seed` - Reset with sample data
7. `make logs` - View server logs
8. `make restart` - Restart server
9. `make db-migrate` - Create migration
10. `make help` - See all commands

---

**For complete operational procedures, see: `docs/OPERATIONAL_RUNBOOK.md`**
