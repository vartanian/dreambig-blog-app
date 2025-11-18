# OPERATIONAL TOOLS - INSTALLATION GUIDE

This guide shows you how to install all the operational tools and scripts for the DreamBigTechnologies.com blog project.

---

## 📦 FILES TO INSTALL

From the outputs folder, you received these files:

**Core Operational Files:**
1. `Makefile` - Main operations interface
2. `package.json` - Server package.json with scripts
3. `seed.js` - Database seeding script
4. `OPERATIONAL_RUNBOOK.md` - Complete procedures guide

**Shell Scripts:**
5. `health-check.sh` - System health verification
6. `test-api.sh` - API testing automation
7. `backup-database.sh` - Database backup with rotation
8. `deploy-prepare.sh` - Pre-deployment checks
9. `deploy.sh` - Production deployment automation

---

## 🗂️ PROJECT STRUCTURE

Here's where each file should go:

```
dreambig-blog-app/
├── Makefile                          # Root level
│
├── scripts/                          # Create this directory
│   ├── health-check.sh
│   ├── test-api.sh
│   ├── backup-database.sh
│   ├── deploy-prepare.sh
│   └── deploy.sh
│
├── server/
│   ├── package.json                  # Replace existing
│   └── prisma/
│       └── seed.js                   # Add here
│
└── docs/
    └── OPERATIONAL_RUNBOOK.md        # Add to docs
```

---

## 🚀 INSTALLATION STEPS

### Step 1: Navigate to Project

```bash
cd /Users/vartanian/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app
```

### Step 2: Create Scripts Directory

```bash
mkdir -p scripts
```

### Step 3: Copy Files

**Copy from your downloads/outputs to project:**

```bash
# Copy Makefile to root
cp ~/Downloads/Makefile ./

# Copy scripts
cp ~/Downloads/health-check.sh ./scripts/
cp ~/Downloads/test-api.sh ./scripts/
cp ~/Downloads/backup-database.sh ./scripts/
cp ~/Downloads/deploy-prepare.sh ./scripts/
cp ~/Downloads/deploy.sh ./scripts/

# Copy seed script
cp ~/Downloads/seed.js ./server/prisma/

# Copy operational runbook
cp ~/Downloads/OPERATIONAL_RUNBOOK.md ./docs/

# Copy updated package.json (backup existing first)
cp ./server/package.json ./server/package.json.backup
cp ~/Downloads/package.json ./server/
```

### Step 4: Make Scripts Executable

```bash
chmod +x scripts/*.sh
chmod +x Makefile
```

### Step 5: Update Package.json

```bash
cd server

# Install prisma as dev dependency if not already
npm install --save-dev prisma

# Verify scripts are available
npm run
```

### Step 6: Configure Scripts

**Edit deploy.sh with your server details:**

```bash
nano scripts/deploy.sh

# Update these variables:
PRODUCTION_SERVER="deploy@your-server-ip"
PRODUCTION_PATH="~/apps/dreambig-blog-app"
GIT_REPO="origin"
GIT_BRANCH="main"
```

**Edit backup-database.sh if needed:**

```bash
nano scripts/backup-database.sh

# Update if different:
DB_NAME="dreambig_blog"
DB_USER="vartanian"
```

### Step 7: Create Backup Directory

```bash
mkdir -p backups/database
```

### Step 8: Test Installation

```bash
# Test Makefile
make help
# Should show all available commands

# Test health check
make health
# Should run health checks

# Test database backup
make db-backup
# Should create backup in backups/database/
```

---

## ✅ VERIFICATION CHECKLIST

Run through this checklist to verify everything is installed:

```bash
# 1. Makefile exists and works
make help
# ✅ Shows list of commands

# 2. Scripts exist and are executable
ls -la scripts/
# ✅ All .sh files have execute permissions (x)

# 3. Seed script exists
ls -la server/prisma/seed.js
# ✅ File exists

# 4. Package.json has new scripts
cd server && npm run
# ✅ Shows scripts like seed, db:backup, health, etc.

# 5. Health check works
make health
# ✅ Runs all health checks

# 6. API tests work (server must be running)
make start  # In one terminal
make test-api  # In another terminal
# ✅ All API tests pass

# 7. Database operations work
make db-studio
# ✅ Opens Prisma Studio

# 8. Backup works
make db-backup
# ✅ Creates backup file

# 9. Seed works
make db-seed
# ✅ Seeds database with sample data
```

---

## 📚 USAGE EXAMPLES

### Daily Development

```bash
# Start your day
make health          # Check everything is working
make start           # Start development server

# During development
make db-studio       # View/edit database
make test-api        # Test your changes

# End your day
make db-backup       # Backup your work
git commit & push    # Save code
```

### Database Tasks

```bash
# Create new migration
make db-migrate
# Enter migration name when prompted

# Seed database
make db-seed

# Backup database
make db-backup

# Open Prisma Studio
make db-studio

# Reset database (development only!)
make db-reset
```

### Testing

```bash
# Health check
make health

# API tests
make test-api

# Both
make health && make test-api
```

### Deployment

```bash
# Prepare for deployment
make deploy-prepare

# Deploy to production
make deploy
```

---

## 🔧 TROUBLESHOOTING

### "make: command not found"

**Solution:** Install make

```bash
# macOS
xcode-select --install

# Verify
which make
```

### "Permission denied" when running scripts

**Solution:** Make scripts executable

```bash
chmod +x scripts/*.sh
chmod +x Makefile
```

### "No such file or directory: ./scripts/..."

**Solution:** Ensure scripts directory exists and files are there

```bash
ls -la scripts/
# Should show all .sh files

# If missing, copy them again from Step 3
```

### Health check fails

**Solution:** Start required services

```bash
# Start PostgreSQL
brew services start postgresql@16

# Start server
cd server && npm run dev
```

### Seed script fails

**Solution:** Ensure Prisma Client is generated

```bash
cd server
npx prisma generate
npm run seed
```

---

## 📖 DOCUMENTATION

After installation, refer to:

1. **Makefile** - Run `make help` to see all commands
2. **OPERATIONAL_RUNBOOK.md** - Complete procedures
3. **Package.json scripts** - Run `npm run` in server/ to see all scripts

---

## 🎯 NEXT STEPS

After installation:

1. **Test everything:**
   ```bash
   make health
   make test-api
   ```

2. **Seed your database:**
   ```bash
   make db-seed
   ```

3. **Create your first backup:**
   ```bash
   make db-backup
   ```

4. **Read the operational runbook:**
   ```bash
   cat docs/OPERATIONAL_RUNBOOK.md
   ```

5. **Start developing:**
   ```bash
   make start
   ```

---

## 🤝 TEAM ONBOARDING

When onboarding new developers:

1. Give them this installation guide
2. Have them run through verification checklist
3. Show them `make help`
4. Walk through operational runbook
5. Have them run `make test-api` to verify setup

---

## 📝 MAINTENANCE

**Update these tools when:**
- Adding new operational procedures
- Changing infrastructure
- Discovering better practices
- Team feedback

**To update:**
1. Edit the relevant script/file
2. Test changes
3. Update version in comments
4. Commit to Git
5. Notify team

---

**Installation Complete!** 🎉

You now have a professional operational toolkit for:
- Daily development tasks
- Database management
- Testing and verification
- Production deployment
- Incident response
- Maintenance procedures

Run `make help` to get started!
