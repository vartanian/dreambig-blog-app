#!/bin/bash
# Deployment Preparation Script
# Runs all pre-deployment checks and prepares application for production

set -e

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 Deployment Preparation${NC}"
echo "========================="
echo ""

CHECKS_PASSED=0
CHECKS_FAILED=0
DEPLOYMENT_READY=true

check() {
    echo -n "Checking: $1... "
}

pass() {
    CHECKS_PASSED=$((CHECKS_PASSED + 1))
    echo -e "${GREEN}✅${NC}"
}

fail() {
    CHECKS_FAILED=$((CHECKS_FAILED + 1))
    DEPLOYMENT_READY=false
    echo -e "${RED}❌${NC}"
    echo "  ❌ $1"
}

warn() {
    echo -e "${YELLOW}⚠️${NC}"
    echo "  ⚠️  $1"
}

# 1. Check Git status
echo "📋 Git Checks"
echo "-------------"
check "Git repository clean"
if [ -z "$(git status --porcelain)" ]; then
    pass
else
    fail "Uncommitted changes found. Commit or stash changes before deploying."
fi

check "On main/master branch"
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "master" ]; then
    pass
else
    warn "Not on main/master branch (current: $CURRENT_BRANCH)"
fi

check "Up to date with remote"
git fetch origin &> /dev/null
LOCAL=$(git rev-parse @)
REMOTE=$(git rev-parse @{u})
if [ "$LOCAL" = "$REMOTE" ]; then
    pass
else
    fail "Local branch is behind remote. Pull latest changes."
fi

# 2. Check Environment
echo ""
echo "⚙️  Environment Checks"
echo "--------------------"
check "Production .env exists"
if [ -f "server/.env.production" ]; then
    pass
else
    fail "server/.env.production file not found"
fi

check "JWT_SECRET is strong"
if [ -f "server/.env.production" ]; then
    JWT_SECRET=$(grep "JWT_SECRET=" server/.env.production | cut -d '=' -f2 | tr -d '"')
    if [ ${#JWT_SECRET} -ge 32 ]; then
        pass
    else
        fail "JWT_SECRET must be at least 32 characters"
    fi
fi

check "NODE_ENV set to production"
if grep -q "NODE_ENV=production" server/.env.production; then
    pass
else
    fail "NODE_ENV must be set to 'production'"
fi

# 3. Check Dependencies
echo ""
echo "📦 Dependency Checks"
echo "-------------------"
check "Server dependencies up to date"
cd server
if npm outdated | grep -q "Package"; then
    warn "Some dependencies are outdated. Consider updating."
else
    pass
fi
cd ..

check "No known vulnerabilities"
cd server
VULNS=$(npm audit --audit-level=moderate 2>&1 | grep "found" || true)
if [ -z "$VULNS" ]; then
    pass
else
    warn "Vulnerabilities found: $VULNS"
fi
cd ..

# 4. Check Database
echo ""
echo "🗄️  Database Checks"
echo "-----------------"
check "Database migrations are applied"
cd server
MIGRATION_STATUS=$(npx prisma migrate status 2>&1 || true)
if echo "$MIGRATION_STATUS" | grep -q "Database schema is up to date"; then
    pass
else
    fail "Pending database migrations. Run: npx prisma migrate deploy"
fi
cd ..

# 5. Run Tests
echo ""
echo "🧪 Running Tests"
echo "---------------"
check "API tests"
if ./scripts/test-api.sh > /dev/null 2>&1; then
    pass
else
    fail "API tests failed. Fix failing tests before deploying."
fi

# 6. Build for Production
echo ""
echo "🔨 Production Build"
echo "-------------------"
check "Building server"
cd server
if npm install --production > /dev/null 2>&1; then
    pass
else
    fail "Server build failed"
fi
cd ..

check "Building client"
if [ -d "client" ]; then
    cd client
    if npm run build > /dev/null 2>&1; then
        pass
        BUILD_SIZE=$(du -sh dist 2>/dev/null | cut -f1)
        echo "  📦 Build size: $BUILD_SIZE"
    else
        fail "Client build failed"
    fi
    cd ..
else
    warn "Client directory not found (Phase 2 not started)"
fi

# 7. Create Backup
echo ""
echo "💾 Creating Backup"
echo "-----------------"
check "Database backup"
if ./scripts/backup-database.sh > /dev/null 2>&1; then
    pass
else
    warn "Backup failed. Continuing anyway."
fi

# 8. Security Checks
echo ""
echo "🔒 Security Checks"
echo "-----------------"
check ".env files not in git"
if git ls-files | grep -q "\.env"; then
    fail ".env files are tracked by git. Add to .gitignore immediately!"
else
    pass
fi

check "No console.log in production code"
if grep -r "console\.log" server/controllers server/routes server/middleware 2>/dev/null | grep -v "//"; then
    warn "console.log statements found in production code"
else
    pass
fi

# Summary
echo ""
echo "========================="
echo "📊 Summary"
echo "========================="
echo "Checks passed: $CHECKS_PASSED"
echo "Checks failed: $CHECKS_FAILED"
echo ""

if [ "$DEPLOYMENT_READY" = true ]; then
    echo -e "${GREEN}✅ Ready for deployment!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Review deployment configuration"
    echo "2. Run: make deploy"
    echo "3. Monitor logs after deployment"
    exit 0
else
    echo -e "${RED}❌ Not ready for deployment!${NC}"
    echo ""
    echo "Please fix the issues above before deploying."
    exit 1
fi
