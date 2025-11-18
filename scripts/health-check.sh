#!/bin/bash
# Health Check Script
# Verifies all systems are running correctly

set -e

echo "🏥 DreamBigTechnologies.com - System Health Check"
echo "=================================================="
echo ""

HEALTH_STATUS=0

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check functions
check_pass() {
    echo -e "${GREEN}✅ $1${NC}"
}

check_fail() {
    echo -e "${RED}❌ $1${NC}"
    HEALTH_STATUS=1
}

check_warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# 1. Check Node.js
echo "📦 Checking Node.js..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    check_pass "Node.js installed: $NODE_VERSION"
else
    check_fail "Node.js not installed"
fi
echo ""

# 2. Check PostgreSQL
echo "🗄️  Checking PostgreSQL..."
if command -v psql &> /dev/null; then
    PG_VERSION=$(psql --version | awk '{print $3}')
    check_pass "PostgreSQL installed: $PG_VERSION"
    
    # Check if PostgreSQL is running
    if pg_isready &> /dev/null; then
        check_pass "PostgreSQL is running"
    else
        check_fail "PostgreSQL is not running"
    fi
    
    # Check if database exists
    if psql -lqt | cut -d \| -f 1 | grep -qw dreambig_blog; then
        check_pass "Database 'dreambig_blog' exists"
    else
        check_fail "Database 'dreambig_blog' not found"
    fi
else
    check_fail "PostgreSQL not installed"
fi
echo ""

# 3. Check Server
echo "🚀 Checking Server..."
if lsof -i :5001 &> /dev/null; then
    check_pass "Server is running on port 5001"
    
    # Check API health endpoint
    if curl -s http://localhost:5001/api &> /dev/null; then
        check_pass "API health endpoint responding"
    else
        check_warn "API health endpoint not responding"
    fi
else
    check_fail "Server is not running on port 5001"
fi
echo ""

# 4. Check Disk Space
echo "💾 Checking Disk Space..."
DISK_USAGE=$(df -h . | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -lt 80 ]; then
    check_pass "Disk usage: ${DISK_USAGE}%"
elif [ "$DISK_USAGE" -lt 90 ]; then
    check_warn "Disk usage high: ${DISK_USAGE}%"
else
    check_fail "Disk usage critical: ${DISK_USAGE}%"
fi
echo ""

# 5. Check Memory
echo "🧠 Checking Memory..."
if command -v free &> /dev/null; then
    MEM_USAGE=$(free | awk 'NR==2 {printf "%.0f", $3/$2 * 100}')
    if [ "$MEM_USAGE" -lt 80 ]; then
        check_pass "Memory usage: ${MEM_USAGE}%"
    elif [ "$MEM_USAGE" -lt 90 ]; then
        check_warn "Memory usage high: ${MEM_USAGE}%"
    else
        check_fail "Memory usage critical: ${MEM_USAGE}%"
    fi
else
    check_warn "Cannot check memory (free command not available)"
fi
echo ""

# 6. Check Dependencies
echo "📚 Checking Dependencies..."
if [ -d "server/node_modules" ]; then
    check_pass "Server dependencies installed"
else
    check_fail "Server dependencies not installed (run: npm install)"
fi

if [ -d "client/node_modules" ]; then
    check_pass "Client dependencies installed"
else
    check_warn "Client dependencies not installed (Phase 2)"
fi
echo ""

# 7. Check Environment
echo "⚙️  Checking Environment..."
if [ -f "server/.env" ]; then
    check_pass ".env file exists"
    
    # Check required env vars
    if grep -q "DATABASE_URL=" server/.env; then
        check_pass "DATABASE_URL configured"
    else
        check_fail "DATABASE_URL not configured"
    fi
    
    if grep -q "JWT_SECRET=" server/.env; then
        check_pass "JWT_SECRET configured"
    else
        check_fail "JWT_SECRET not configured"
    fi
else
    check_fail ".env file not found"
fi
echo ""

# 8. Check Prisma
echo "🔷 Checking Prisma..."
if [ -d "server/prisma" ]; then
    check_pass "Prisma directory exists"
    
    if [ -f "server/prisma/schema.prisma" ]; then
        check_pass "Prisma schema exists"
    else
        check_fail "Prisma schema not found"
    fi
    
    if [ -d "server/node_modules/.prisma" ]; then
        check_pass "Prisma Client generated"
    else
        check_warn "Prisma Client not generated (run: npx prisma generate)"
    fi
else
    check_fail "Prisma directory not found"
fi
echo ""

# Summary
echo "=================================================="
if [ $HEALTH_STATUS -eq 0 ]; then
    echo -e "${GREEN}✅ All systems operational!${NC}"
else
    echo -e "${RED}❌ Some checks failed. Please review above.${NC}"
fi
echo ""

exit $HEALTH_STATUS
