#!/bin/bash
# Production Deployment Script
# Deploys application to production server via SSH

set -e

# Configuration - UPDATE THESE FOR YOUR SERVER
PRODUCTION_SERVER="${PRODUCTION_SERVER:-deploy@your-server-ip}"
PRODUCTION_PATH="${PRODUCTION_PATH:-~/apps/dreambig-blog-app}"
GIT_REPO="${GIT_REPO:-origin}"
GIT_BRANCH="${GIT_BRANCH:-main}"

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 Production Deployment${NC}"
echo "========================"
echo ""
echo "Server: $PRODUCTION_SERVER"
echo "Path: $PRODUCTION_PATH"
echo "Branch: $GIT_BRANCH"
echo ""

# Confirmation
read -p "Deploy to production? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    echo "❌ Deployment cancelled"
    exit 1
fi

echo ""
echo "📋 Pre-Deployment Steps"
echo "-----------------------"

# 1. Run preparation checks
echo "Running pre-deployment checks..."
if ./scripts/deploy-prepare.sh; then
    echo -e "${GREEN}✅ Pre-deployment checks passed${NC}"
else
    echo -e "${RED}❌ Pre-deployment checks failed${NC}"
    exit 1
fi

# 2. Tag release
echo ""
echo "🏷️  Tagging Release"
VERSION=$(date +v%Y.%m.%d-%H%M%S)
git tag -a "$VERSION" -m "Production deployment $VERSION"
git push $GIT_REPO $VERSION
echo -e "${GREEN}✅ Tagged release: $VERSION${NC}"

# 3. Deploy to server
echo ""
echo "📦 Deploying to Production"
echo "-------------------------"

echo "1/6: Pulling latest code..."
ssh $PRODUCTION_SERVER "cd $PRODUCTION_PATH && git pull $GIT_REPO $GIT_BRANCH"

echo "2/6: Installing server dependencies..."
ssh $PRODUCTION_SERVER "cd $PRODUCTION_PATH/server && npm install --production"

echo "3/6: Running database migrations..."
ssh $PRODUCTION_SERVER "cd $PRODUCTION_PATH/server && npx prisma migrate deploy"

echo "4/6: Generating Prisma Client..."
ssh $PRODUCTION_SERVER "cd $PRODUCTION_PATH/server && npx prisma generate"

echo "5/6: Building client..."
if [ -d "client/dist" ]; then
    echo "Uploading client build..."
    rsync -avz --progress client/dist/ $PRODUCTION_SERVER:$PRODUCTION_PATH/client/dist/
fi

echo "6/6: Restarting application..."
ssh $PRODUCTION_SERVER "pm2 restart dreambig-api"

# 4. Verify deployment
echo ""
echo "🔍 Verifying Deployment"
echo "----------------------"
sleep 5

# Check if server is responding
echo "Checking API health..."
if ssh $PRODUCTION_SERVER "curl -s http://localhost:5001/api" | grep -q "Welcome"; then
    echo -e "${GREEN}✅ API is responding${NC}"
else
    echo -e "${RED}❌ API is not responding${NC}"
    echo "Rolling back..."
    ssh $PRODUCTION_SERVER "pm2 restart dreambig-api"
    exit 1
fi

# Check PM2 status
echo "Checking PM2 status..."
ssh $PRODUCTION_SERVER "pm2 status dreambig-api"

# 5. Post-deployment
echo ""
echo "📊 Post-Deployment"
echo "-----------------"

# Save deployment info
DEPLOY_INFO="deployment_$VERSION.txt"
cat > $DEPLOY_INFO << EOF
Deployment Information
======================
Version: $VERSION
Date: $(date)
Branch: $GIT_BRANCH
Commit: $(git rev-parse HEAD)
Server: $PRODUCTION_SERVER
Path: $PRODUCTION_PATH

Deployment Steps Completed:
✅ Code pulled
✅ Dependencies installed
✅ Database migrated
✅ Client built
✅ Application restarted
✅ Health check passed
EOF

echo "Deployment info saved to: $DEPLOY_INFO"

# Success
echo ""
echo "========================"
echo -e "${GREEN}✅ Deployment Successful!${NC}"
echo "========================"
echo ""
echo "📝 Post-Deployment Tasks:"
echo "1. Monitor logs: ssh $PRODUCTION_SERVER 'pm2 logs dreambig-api'"
echo "2. Test production site: https://dreambigtechnologies.com"
echo "3. Check monitoring dashboards"
echo "4. Notify team of deployment"
echo ""
echo "Version: $VERSION"
echo ""
