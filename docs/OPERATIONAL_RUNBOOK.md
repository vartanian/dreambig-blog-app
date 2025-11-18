# OPERATIONAL RUNBOOK
# DreamBigTechnologies.com Blog Platform

**Last Updated:** November 18, 2025  
**Version:** 1.0  
**Maintainer:** Development Team

---

## 📋 TABLE OF CONTENTS

1. [Daily Operations](#daily-operations)
2. [Database Operations](#database-operations)
3. [Deployment Procedures](#deployment-procedures)
4. [Incident Response](#incident-response)
5. [Maintenance Procedures](#maintenance-procedures)
6. [Monitoring & Alerts](#monitoring--alerts)

---

## 🔄 DAILY OPERATIONS

### Starting Development Work

```bash
# 1. Navigate to project
cd /Users/vartanian/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app

# 2. Pull latest changes
git pull origin main

# 3. Check system health
make health

# 4. Start development server
make start

# Server now running at http://localhost:5001
```

**Expected Output:**
- ✅ All health checks pass
- ✅ Server starts without errors
- ✅ Can access http://localhost:5001/api

**If Issues Occur:** See [Troubleshooting](#troubleshooting) section

---

### Stopping Development Work

```bash
# 1. Stop server (Ctrl+C in terminal)
# OR
make stop

# 2. Commit your work
git add .
git commit -m "feat: description of changes"
git push

# 3. Optional: backup database
make db-backup
```

---

## 🗄️ DATABASE OPERATIONS

### Creating a New Migration

**When:** Adding/modifying database schema

```bash
# 1. Edit prisma/schema.prisma
# Add your changes

# 2. Create migration
make db-migrate
# OR
cd server && npx prisma migrate dev --name add_user_avatar

# 3. Verify migration
make db-studio
```

**Checklist:**
- [ ] Schema changes tested locally
- [ ] Migration name is descriptive
- [ ] Migration reviewed in prisma/migrations/
- [ ] Database still works after migration
- [ ] Changes committed to Git

---

### Seeding Database

**When:** Setting up new environment or resetting data

```bash
# Run seed script
make db-seed
# OR
cd server && npm run seed
```

**What it creates:**
- Admin user: `admin@dreambigtechnologies.com` / `AdminPass123!`
- Sample user: `john@example.com` / `User123!`
- 3-4 sample blog posts

---

### Backing Up Database

**When:** Before major changes, migrations, or deployments

```bash
# Create backup
make db-backup
# OR
./scripts/backup-database.sh

# Backup saved to: backups/database/dreambig_blog_YYYYMMDD_HHMMSS.sql.gz
```

**Backup Schedule:**
- **Manual:** Before all migrations and deployments
- **Automated:** Daily at 2 AM (production only)
- **Retention:** 30 days

---

### Restoring from Backup

**When:** Recovery from data loss or rollback

```bash
# 1. List available backups
ls -lh backups/database/

# 2. Choose backup file
# Example: dreambig_blog_20251118_140000.sql.gz

# 3. Restore
gunzip < backups/database/dreambig_blog_20251118_140000.sql.gz | \
  psql -U vartanian dreambig_blog

# 4. Verify restoration
make db-studio
```

**⚠️ WARNING:** This will overwrite current database!

---

### Resetting Database

**When:** Development only - starting fresh

```bash
# Reset database (DELETES ALL DATA)
make db-reset

# Confirm when prompted

# Re-seed with sample data
make db-seed
```

**NEVER run this in production!**

---

## 🚀 DEPLOYMENT PROCEDURES

### Pre-Deployment Checklist

**Run this BEFORE every deployment:**

```bash
# Run automated pre-deployment checks
make deploy-prepare
# OR
./scripts/deploy-prepare.sh
```

**Manual Checklist:**
- [ ] All features tested locally
- [ ] All tests passing (make test-api)
- [ ] No uncommitted changes
- [ ] On main/master branch
- [ ] Production .env configured
- [ ] Database backup created
- [ ] Team notified of deployment
- [ ] Maintenance window scheduled (if needed)

---

### Production Deployment

**Prerequisites:**
- Pre-deployment checks passed
- SSH access to production server
- PM2 running on production server

```bash
# 1. Run deployment script
make deploy
# OR
./scripts/deploy.sh

# Script will:
# - Confirm deployment
# - Run pre-checks
# - Tag release
# - Pull code on server
# - Install dependencies
# - Run migrations
# - Build client
# - Restart application
# - Verify deployment

# 2. Monitor deployment
ssh deploy@your-server "pm2 logs dreambig-api"

# 3. Verify production
curl https://api.dreambigtechnologies.com/api
curl https://dreambigtechnologies.com

# 4. Test critical paths
# - User registration
# - User login
# - Create blog post
# - View blog posts
```

**Deployment Timeline:**
- Pre-checks: 2-3 minutes
- Deployment: 3-5 minutes
- Verification: 2-3 minutes
- **Total:** ~10 minutes

---

### Rollback Procedure

**When:** Deployment fails or critical bug found

```bash
# 1. SSH to server
ssh deploy@your-server

# 2. Check previous tags
git tag -l

# 3. Rollback to previous version
git checkout <previous-version-tag>

# 4. Reinstall dependencies
cd server && npm install --production

# 5. Rollback database if needed
cd ..
gunzip < backups/database/latest.sql.gz | psql dreambig_blog

# 6. Restart application
pm2 restart dreambig-api

# 7. Verify
curl http://localhost:5001/api
```

**Post-Rollback:**
- [ ] Document what went wrong
- [ ] Create bug report
- [ ] Fix issue before re-deploying
- [ ] Test thoroughly

---

## 🚨 INCIDENT RESPONSE

### Site is Down

**Severity:** P1 - Critical  
**Response Time:** Immediate

#### Step 1: Verify Outage

```bash
# Check if server is reachable
ping dreambigtechnologies.com

# Check if API is responding
curl https://api.dreambigtechnologies.com/api

# Check uptime monitor (UptimeRobot)
```

#### Step 2: Check Services

```bash
# SSH to server
ssh deploy@your-server

# Check PM2
pm2 status

# Check Nginx
sudo systemctl status nginx

# Check PostgreSQL
sudo systemctl status postgresql
```

#### Step 3: Restart Services

```bash
# Restart application
pm2 restart dreambig-api

# If that doesn't work, restart all
pm2 restart all

# Check logs
pm2 logs dreambig-api --lines 100
```

#### Step 4: Check Logs

```bash
# Application logs
pm2 logs dreambig-api

# Nginx error log
sudo tail -n 100 /var/log/nginx/error.log

# PostgreSQL log
sudo tail -n 100 /var/log/postgresql/postgresql-16-main.log
```

#### Step 5: Escalate if Needed

If restart doesn't fix:
1. Review logs for errors
2. Check database connectivity
3. Consider rollback to previous version
4. Contact hosting provider support

---

### Database Connection Issues

**Severity:** P1 - Critical

```bash
# 1. Check PostgreSQL is running
sudo systemctl status postgresql

# 2. Restart PostgreSQL if needed
sudo systemctl restart postgresql

# 3. Test connection
psql -U deploy -d dreambig_blog -h localhost

# 4. Check connection string in .env
cat server/.env | grep DATABASE_URL

# 5. Check PostgreSQL logs
sudo tail -n 100 /var/log/postgresql/postgresql-16-main.log

# 6. Restart application
pm2 restart dreambig-api
```

---

### High Memory/CPU Usage

**Severity:** P2 - High

```bash
# 1. Check resource usage
htop
# OR
ps aux --sort=-%mem | head -10
ps aux --sort=-%cpu | head -10

# 2. Check PM2 metrics
pm2 monit

# 3. Restart application
pm2 restart dreambig-api

# 4. If persistent, check for:
# - Memory leaks in code
# - Runaway queries
# - Too many connections
# - Insufficient server resources

# 5. Scale up if needed (add more memory/CPU)
```

---

### API Errors

**Severity:** P2 - High

```bash
# 1. Check error logs
pm2 logs dreambig-api --err

# 2. Test specific endpoint
curl -X POST https://api.dreambigtechnologies.com/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test"}'

# 3. Check database
psql dreambig_blog
SELECT COUNT(*) FROM "User";
\q

# 4. Review recent deployments
git log -5

# 5. Consider rollback if recent deployment
```

---

## 🔧 MAINTENANCE PROCEDURES

### Weekly Maintenance

**When:** Every Monday 2 AM (low traffic)

```bash
# 1. Review logs for errors
pm2 logs dreambig-api --lines 500 | grep -i error

# 2. Check disk space
df -h
# Should have > 20% free

# 3. Check database size
psql dreambig_blog
SELECT pg_size_pretty(pg_database_size('dreambig_blog'));
\q

# 4. Verify backups exist
ls -lh backups/database/ | tail -10

# 5. Check SSL certificate expiry
sudo certbot certificates

# 6. Review uptime monitoring (UptimeRobot)

# 7. Update npm packages if needed
cd server && npm outdated
```

---

### Monthly Maintenance

**When:** First Sunday of month

```bash
# 1. Update system packages (production)
ssh deploy@your-server
sudo apt update && sudo apt upgrade -y

# 2. Update Node.js packages
cd ~/apps/dreambig-blog-app/server
npm update
npm audit fix

# 3. Review and rotate logs
pm2 flush

# 4. Test backup restoration
# (on development server only)

# 5. Review security advisories
npm audit
```

---

### Database Maintenance

**When:** Monthly

```bash
# 1. Vacuum database (cleanup)
psql dreambig_blog
VACUUM ANALYZE;
\q

# 2. Check for slow queries
# Review application logs

# 3. Optimize indexes if needed
# Analyze query performance

# 4. Verify backup integrity
# Restore to test environment
```

---

## 📊 MONITORING & ALERTS

### Health Checks

```bash
# Run health check script
make health
# OR
./scripts/health-check.sh
```

**What it checks:**
- ✅ Node.js installed
- ✅ PostgreSQL running
- ✅ Server running on port 5001
- ✅ API responding
- ✅ Disk space < 80%
- ✅ Memory usage < 80%
- ✅ Dependencies installed
- ✅ Environment configured

---

### Setting Up Monitoring

**UptimeRobot (Recommended - Free):**

1. Sign up: https://uptimerobot.com
2. Add monitors:
   - https://dreambigtechnologies.com (HTTP, 5 min interval)
   - https://api.dreambigtechnologies.com/api (HTTP, 5 min interval)
3. Configure alerts:
   - Email notifications
   - Slack webhook (if using Slack)
4. Set up status page (optional, public)

**PM2 Monitoring:**

```bash
# Real-time monitoring
pm2 monit

# Process status
pm2 status

# Resource usage
pm2 describe dreambig-api
```

---

### Alert Response Times

| Severity | Response Time | Example |
|----------|---------------|---------|
| P1 (Critical) | Immediate | Site down, database down |
| P2 (High) | 15 minutes | API errors, slow performance |
| P3 (Medium) | 2 hours | Non-critical bugs |
| P4 (Low) | Next business day | Feature requests |

---

## 📞 ESCALATION

### On-Call Rotation

**Primary:** [Name] - [Phone] - [Email]  
**Secondary:** [Name] - [Phone] - [Email]  
**Manager:** [Name] - [Phone] - [Email]

### Emergency Contacts

**Hosting Provider:** DigitalOcean Support  
**Domain Registrar:** [Registrar] Support  
**Database Expert:** [Name/Service]

---

## 📝 RUNBOOK UPDATES

**This runbook should be updated when:**
- Adding new operational procedures
- Changing deployment process
- Discovering new issues
- Updating monitoring setup
- Changing infrastructure

**To update:**
1. Edit this file
2. Test procedures
3. Get review from team
4. Commit changes
5. Notify team of updates

---

## ✅ QUICK REFERENCE

### Most Common Commands

```bash
# Start server
make start

# Check health
make health

# Run tests
make test-api

# Create migration
make db-migrate

# Backup database
make db-backup

# Deploy to production
make deploy

# View logs
pm2 logs dreambig-api
```

### Emergency Procedures

**Site Down:**
1. `ssh deploy@server`
2. `pm2 restart dreambig-api`
3. `pm2 logs dreambig-api`

**Database Issues:**
1. `sudo systemctl restart postgresql`
2. `pm2 restart dreambig-api`

**Rollback:**
1. `git checkout <previous-tag>`
2. `pm2 restart dreambig-api`

---

**END OF RUNBOOK**

For questions or updates, contact: [Your Contact Info]
