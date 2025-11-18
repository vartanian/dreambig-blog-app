# Production Deployment Runbook

> Step-by-step guide for deploying DreamBigTechnologies.com Blog to production.

**Target:** Phase 5 - Deployment  
**Prerequisites:** Phase 1-4 Complete  
**Estimated Time:** 2-4 hours (first deployment)

---

## 📋 Pre-Deployment Checklist

### Code Readiness

- [ ] All tests passing locally
- [ ] All features from Phase 1-4 complete
- [ ] No console.log statements in production code
- [ ] Environment variables documented
- [ ] Database migrations tested
- [ ] API endpoints documented
- [ ] Frontend builds successfully
- [ ] Git repository up to date
- [ ] README.md complete

### Security Checklist

- [ ] Strong JWT secret generated (32+ characters)
- [ ] Database password is secure
- [ ] No secrets committed to Git
- [ ] .gitignore includes .env files
- [ ] HTTPS will be enabled (Let's Encrypt)
- [ ] CORS configured for production domain
- [ ] Rate limiting implemented (Phase 4)
- [ ] Input validation on all endpoints
- [ ] SQL injection protection (Prisma handles this)
- [ ] XSS protection enabled

### Documentation Checklist

- [ ] API documentation complete (API.md)
- [ ] Developer guide complete (DEVELOPER_GUIDE.md)
- [ ] Deployment runbook reviewed (this file)
- [ ] Environment variables documented
- [ ] Database schema documented
- [ ] Backup procedures documented

---

## 🎯 Deployment Options Comparison

### Option A: AWS (Recommended for Learning)

**Cost:** ~$15-25/month  
**Complexity:** Medium  
**Scalability:** Excellent  
**Free Tier:** 12 months

**Components:**
- EC2 t3.micro (backend)
- RDS PostgreSQL t3.micro OR PostgreSQL on EC2
- S3 + CloudFront (frontend)
- Route 53 (DNS)

### Option B: Google Cloud Platform

**Cost:** ~$10-20/month  
**Complexity:** Medium  
**Scalability:** Excellent  
**Free Tier:** Always free tier available

**Components:**
- Compute Engine e2-micro (backend)
- Cloud SQL OR PostgreSQL on VM
- Cloud Storage + CDN (frontend)
- Cloud DNS

### Option C: VPS (Cheapest)

**Cost:** ~$5-6/month  
**Complexity:** Low  
**Scalability:** Manual  
**Free Tier:** None

**Providers:**
- DigitalOcean ($6/month droplet)
- Linode ($5/month)
- Vultr ($5/month)

**This guide focuses on Option C (VPS)** as it's the most cost-effective and straightforward.

---

## 🚀 VPS Deployment Guide

### Phase 1: Server Setup (30 minutes)

#### Step 1.1: Create VPS

1. **Sign up for DigitalOcean** (or Linode/Vultr)
2. **Create Droplet:**
   - Image: Ubuntu 24.04 LTS
   - Plan: Basic ($6/month)
   - CPU: 1 vCPU
   - Memory: 1GB RAM
   - Storage: 25GB SSD
   - Region: Choose closest to your users
   - SSH Key: Add your public key

3. **Note your server IP:** `123.456.789.012`

#### Step 1.2: Initial Server Configuration

```bash
# SSH into server
ssh root@123.456.789.012

# Update system
apt update && apt upgrade -y

# Create deploy user
adduser deploy
# Set strong password when prompted

# Add deploy to sudo group
usermod -aG sudo deploy

# Switch to deploy user
su - deploy

# Create SSH directory
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Add your SSH key (from local machine)
# Local: cat ~/.ssh/id_rsa.pub
# Server: nano ~/.ssh/authorized_keys (paste key)
chmod 600 ~/.ssh/authorized_keys

# Exit and login as deploy
exit
exit
ssh deploy@123.456.789.012
```

#### Step 1.3: Install Node.js

```bash
# Install Node.js 20.x
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installation
node --version    # Should be v20.x.x
npm --version
```

#### Step 1.4: Install PostgreSQL

```bash
# Install PostgreSQL 16
sudo apt install -y postgresql postgresql-contrib

# Start PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Verify installation
sudo systemctl status postgresql
```

#### Step 1.5: Configure PostgreSQL

```bash
# Switch to postgres user
sudo -u postgres psql

# Inside PostgreSQL:
-- Create database
CREATE DATABASE dreambig_blog;

-- Create user with secure password
CREATE USER deploy WITH PASSWORD 'CHANGE_THIS_SECURE_PASSWORD';

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE dreambig_blog TO deploy;

-- Exit
\q

# Test connection
psql -U deploy -d dreambig_blog -h localhost
# Enter password when prompted
# Type \q to exit
```

#### Step 1.6: Install Nginx

```bash
# Install Nginx
sudo apt install -y nginx

# Start Nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Check status
sudo systemctl status nginx

# Test: Open browser to http://123.456.789.012
# You should see "Welcome to nginx!"
```

---

### Phase 2: Application Deployment (45 minutes)

#### Step 2.1: Clone Repository

```bash
# Create app directory
mkdir -p ~/apps
cd ~/apps

# Clone repository
git clone https://github.com/yourusername/dreambig-blog-app.git
cd dreambig-blog-app

# Or if private repo:
git clone git@github.com:yourusername/dreambig-blog-app.git
```

#### Step 2.2: Setup Backend

```bash
cd ~/apps/dreambig-blog-app/server

# Install dependencies
npm install --production

# Create .env file
nano .env
```

**Production .env file:**

```bash
# Database
DATABASE_URL="postgresql://deploy:CHANGE_THIS_SECURE_PASSWORD@localhost:5432/dreambig_blog?schema=public"

# JWT (GENERATE NEW SECRET!)
JWT_SECRET="GENERATE-A-STRONG-RANDOM-SECRET-32-CHARS-OR-MORE"

# Server
PORT=5001
NODE_ENV=production

# CORS
CORS_ORIGIN="https://dreambigtechnologies.com"
```

**Generate strong JWT secret:**

```bash
# On server, generate random secret
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
# Use this output as JWT_SECRET
```

#### Step 2.3: Run Database Migrations

```bash
cd ~/apps/dreambig-blog-app/server

# Generate Prisma Client
npx prisma generate

# Run migrations
npx prisma migrate deploy

# Verify tables created
psql -U deploy -d dreambig_blog -h localhost
\dt
# Should see User and BlogPost tables
\q
```

#### Step 2.4: Install PM2 (Process Manager)

```bash
# Install PM2 globally
sudo npm install -g pm2

# Start server with PM2
cd ~/apps/dreambig-blog-app/server
pm2 start server.js --name dreambig-api

# Save PM2 process list
pm2 save

# Setup PM2 to start on boot
pm2 startup
# Follow the command it outputs (will be sudo-based)

# Check status
pm2 status
pm2 logs dreambig-api
```

#### Step 2.5: Test Backend

```bash
# Test locally on server
curl http://localhost:5001/api
# Should return: {"message":"Welcome to DreamBigTechnologies.com Blog API"}

# Test registration
curl -X POST http://localhost:5001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email":"admin@dreambigtechnologies.com",
    "password":"AdminPass123!",
    "name":"Admin User"
  }'
```

---

### Phase 3: Frontend Deployment (30 minutes)

#### Step 3.1: Build Frontend

```bash
# On your LOCAL machine (not server)
cd /Users/vartanian/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app/client

# Update API URL for production
nano .env.production

# Add:
VITE_API_URL=https://dreambigtechnologies.com/api

# Build for production
npm run build

# This creates client/dist/ folder with optimized files
```

#### Step 3.2: Upload Frontend to Server

```bash
# From local machine
cd /Users/vartanian/Workspace/CLAUDE_PROJECTS/fullstack-blog-app/dreambig-blog-app/client

# Upload dist folder to server
scp -r dist/ deploy@123.456.789.012:~/apps/dreambig-blog-app/client/

# Or use rsync (better for updates)
rsync -avz --progress dist/ deploy@123.456.789.012:~/apps/dreambig-blog-app/client/dist/
```

---

### Phase 4: Nginx Configuration (30 minutes)

#### Step 4.1: Configure Nginx

```bash
# On server
sudo nano /etc/nginx/sites-available/dreambigtechnologies
```

**Nginx configuration file:**

```nginx
# Backend API
server {
    listen 80;
    server_name api.dreambigtechnologies.com;

    location / {
        proxy_pass http://localhost:5001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}

# Frontend
server {
    listen 80;
    server_name dreambigtechnologies.com www.dreambigtechnologies.com;

    root /home/deploy/apps/dreambig-blog-app/client/dist;
    index index.html;

    # Gzip compression
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;

    # React Router (SPA) - all routes to index.html
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

#### Step 4.2: Enable Site

```bash
# Create symbolic link
sudo ln -s /etc/nginx/sites-available/dreambigtechnologies /etc/nginx/sites-enabled/

# Test Nginx configuration
sudo nginx -t

# If test passes, restart Nginx
sudo systemctl restart nginx

# Check status
sudo systemctl status nginx
```

---

### Phase 5: Domain Configuration (15 minutes)

#### Step 5.1: Configure DNS

**In your domain registrar (e.g., Namecheap, GoDaddy):**

Add these DNS records:

| Type | Name | Value | TTL |
|------|------|-------|-----|
| A | @ | 123.456.789.012 | 300 |
| A | www | 123.456.789.012 | 300 |
| A | api | 123.456.789.012 | 300 |

**Wait for DNS propagation (5-60 minutes)**

Check propagation:
```bash
# From local machine
nslookup dreambigtechnologies.com
nslookup www.dreambigtechnologies.com
nslookup api.dreambigtechnologies.com
```

---

### Phase 6: SSL Certificate (15 minutes)

#### Step 6.1: Install Certbot

```bash
# On server
sudo apt install -y certbot python3-certbot-nginx
```

#### Step 6.2: Obtain SSL Certificates

```bash
# Get certificates for all domains
sudo certbot --nginx -d dreambigtechnologies.com -d www.dreambigtechnologies.com -d api.dreambigtechnologies.com

# Follow prompts:
# 1. Enter email address
# 2. Agree to terms
# 3. Choose whether to redirect HTTP to HTTPS (choose 2 - redirect)
```

#### Step 6.3: Test SSL

```bash
# Test from local machine
curl https://dreambigtechnologies.com
curl https://api.dreambigtechnologies.com/api

# Test auto-renewal (dry run)
sudo certbot renew --dry-run
```

**Certificates auto-renew every 90 days!**

---

### Phase 7: Final Testing (30 minutes)

#### Step 7.1: Test Backend API

```bash
# Test health endpoint
curl https://api.dreambigtechnologies.com/api

# Test registration
curl -X POST https://api.dreambigtechnologies.com/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email":"test@example.com",
    "password":"test123",
    "name":"Test User"
  }'

# Test login
curl -X POST https://api.dreambigtechnologies.com/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email":"test@example.com",
    "password":"test123"
  }'

# Save token and test protected endpoint
TOKEN="your-token-here"
curl https://api.dreambigtechnologies.com/api/posts/my/posts \
  -H "Authorization: Bearer $TOKEN"
```

#### Step 7.2: Test Frontend

1. **Open browser:** https://dreambigtechnologies.com
2. **Test pages:**
   - Landing page loads
   - Login page works
   - Register page works
   - Create blog post
   - View blog posts
   - Edit blog post
   - Delete blog post

3. **Test on mobile:**
   - Responsive design works
   - Forms are usable
   - Navigation works

---

## 🔄 Post-Deployment Setup

### Setup Monitoring

#### Step 1: PM2 Monitoring

```bash
# View real-time logs
pm2 logs dreambig-api

# View metrics
pm2 monit

# Setup log rotation
pm2 install pm2-logrotate
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 7
```

#### Step 2: Setup Uptime Monitoring

**Use UptimeRobot (Free):**
1. Sign up at https://uptimerobot.com
2. Add monitors:
   - https://dreambigtechnologies.com (HTTP)
   - https://api.dreambigtechnologies.com/api (HTTP)
3. Configure alerts (email/SMS)

### Setup Backups

#### Database Backups

```bash
# Create backup script
nano ~/backup-db.sh
```

**backup-db.sh:**

```bash
#!/bin/bash
BACKUP_DIR="/home/deploy/backups/database"
DATE=$(date +%Y%m%d_%H%M%S)
FILENAME="dreambig_blog_$DATE.sql"

mkdir -p $BACKUP_DIR
pg_dump -U deploy dreambig_blog > "$BACKUP_DIR/$FILENAME"
gzip "$BACKUP_DIR/$FILENAME"

# Keep only last 30 days
find $BACKUP_DIR -name "*.sql.gz" -mtime +30 -delete

echo "Backup completed: $FILENAME.gz"
```

```bash
# Make executable
chmod +x ~/backup-db.sh

# Test backup
./backup-db.sh

# Setup daily cron job
crontab -e

# Add this line (runs daily at 2 AM):
0 2 * * * /home/deploy/backup-db.sh >> /home/deploy/logs/backup.log 2>&1
```

#### Application Backups

```bash
# Create backup of entire application
tar -czf ~/backups/app-$(date +%Y%m%d).tar.gz \
  ~/apps/dreambig-blog-app
```

### Setup Firewall

```bash
# Install UFW (Uncomplicated Firewall)
sudo apt install -y ufw

# Allow SSH (IMPORTANT - do this first!)
sudo ufw allow 22/tcp

# Allow HTTP and HTTPS
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Enable firewall
sudo ufw enable

# Check status
sudo ufw status
```

---

## 📊 Monitoring & Maintenance

### Daily Checks

```bash
# Check server status
pm2 status

# Check logs for errors
pm2 logs dreambig-api --lines 50 | grep -i error

# Check disk space
df -h

# Check memory usage
free -m
```

### Weekly Tasks

- [ ] Review error logs
- [ ] Check backup files exist
- [ ] Monitor disk space usage
- [ ] Check SSL certificate expiry
- [ ] Review API performance

### Monthly Tasks

- [ ] Update system packages
- [ ] Update Node.js packages
- [ ] Review security advisories
- [ ] Test backup restoration
- [ ] Review costs

---

## 🔄 Updating Application

### Deploy Updates

```bash
# On server
cd ~/apps/dreambig-blog-app

# Pull latest code
git pull origin main

# Backend updates
cd server
npm install --production
npx prisma migrate deploy
npx prisma generate
pm2 restart dreambig-api

# Frontend updates (from local, after building)
# On local:
npm run build
rsync -avz --progress dist/ deploy@123.456.789.012:~/apps/dreambig-blog-app/client/dist/

# Clear browser cache or use Ctrl+Shift+R
```

---

## ⚠️ Troubleshooting Production

### Server Won't Start

```bash
# Check PM2 logs
pm2 logs dreambig-api --lines 100

# Check if port is in use
sudo lsof -i :5001

# Restart PM2
pm2 restart dreambig-api

# If still failing, check database
psql -U deploy -d dreambig_blog -h localhost
```

### Database Connection Issues

```bash
# Check PostgreSQL status
sudo systemctl status postgresql

# Restart PostgreSQL
sudo systemctl restart postgresql

# Check database exists
psql -U deploy -l | grep dreambig_blog

# Test connection
psql -U deploy -d dreambig_blog -h localhost
```

### SSL Certificate Issues

```bash
# Check certificate status
sudo certbot certificates

# Renew certificate
sudo certbot renew

# Check Nginx configuration
sudo nginx -t
sudo systemctl restart nginx
```

### High Memory Usage

```bash
# Check memory
free -m

# Check what's using memory
ps aux --sort=-%mem | head -10

# Restart PM2 if needed
pm2 restart all
```

---

## 🚨 Emergency Procedures

### Site is Down

1. **Check server is reachable:**
   ```bash
   ping dreambigtechnologies.com
   ```

2. **SSH into server:**
   ```bash
   ssh deploy@123.456.789.012
   ```

3. **Check services:**
   ```bash
   pm2 status
   sudo systemctl status nginx
   sudo systemctl status postgresql
   ```

4. **Restart services:**
   ```bash
   pm2 restart dreambig-api
   sudo systemctl restart nginx
   sudo systemctl restart postgresql
   ```

5. **Check logs:**
   ```bash
   pm2 logs dreambig-api --lines 100
   sudo tail -n 100 /var/log/nginx/error.log
   ```

### Restore from Backup

```bash
# Stop application
pm2 stop dreambig-api

# Restore database
gunzip < ~/backups/database/dreambig_blog_20251118_020000.sql.gz | \
  psql -U deploy dreambig_blog

# Restore application
tar -xzf ~/backups/app-20251118.tar.gz -C ~/apps/

# Restart
pm2 restart dreambig-api
```

---

## ✅ Post-Deployment Checklist

- [ ] All API endpoints working on production
- [ ] Frontend loads correctly
- [ ] SSL certificates active (HTTPS working)
- [ ] Database backups configured
- [ ] Monitoring setup (UptimeRobot)
- [ ] Firewall enabled and configured
- [ ] DNS records correct
- [ ] PM2 auto-restart on server reboot
- [ ] Log rotation configured
- [ ] Error tracking working
- [ ] Team has production access
- [ ] Documentation updated with production URLs
- [ ] Cost alerts configured (if using AWS/GCP)

---

## 📞 Support Contacts

**Hosting Provider:** DigitalOcean Support  
**Domain Registrar:** [Your registrar] Support  
**SSL Certificate:** Let's Encrypt (auto-renews)

---

**Deployment Complete! 🎉**

Your application is now live at:
- **Frontend:** https://dreambigtechnologies.com
- **API:** https://api.dreambigtechnologies.com/api
- **Admin:** https://dreambigtechnologies.com/admin (Phase 3+)

---

**Last Updated:** November 18, 2025  
**Version:** 1.0 - Production Deployment Guide
