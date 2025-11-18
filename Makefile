# DreamBigTechnologies.com Blog - Operational Makefile
# Quick access to all common operations

.PHONY: help install start stop restart logs db-migrate db-reset db-studio db-seed db-backup test deploy health

# Default target
help:
	@echo "DreamBigTechnologies.com Blog - Operations"
	@echo ""
	@echo "Development Commands:"
	@echo "  make install        - Install all dependencies"
	@echo "  make start          - Start development server"
	@echo "  make stop           - Stop all servers"
	@echo "  make restart        - Restart development server"
	@echo "  make logs           - View server logs"
	@echo ""
	@echo "Database Commands:"
	@echo "  make db-migrate     - Create and run database migration"
	@echo "  make db-reset       - Reset database (WARNING: deletes data)"
	@echo "  make db-studio      - Open Prisma Studio"
	@echo "  make db-seed        - Seed database with sample data"
	@echo "  make db-backup      - Backup database to file"
	@echo "  make db-restore     - Restore database from backup"
	@echo ""
	@echo "Testing Commands:"
	@echo "  make test           - Run all tests"
	@echo "  make test-api       - Test API endpoints"
	@echo "  make health         - Check system health"
	@echo ""
	@echo "Build Commands:"
	@echo "  make build          - Build for production"
	@echo "  make build-server   - Build server for production"
	@echo "  make build-client   - Build client for production"
	@echo ""
	@echo "Deployment Commands:"
	@echo "  make deploy-prepare - Prepare for deployment"
	@echo "  make deploy         - Deploy to production"
	@echo "  make deploy-rollback - Rollback to previous version"

# ============================================================================
# INSTALLATION
# ============================================================================

install:
	@echo "📦 Installing server dependencies..."
	cd server && npm install
	@echo "📦 Installing client dependencies..."
	cd client && npm install
	@echo "✅ Installation complete!"

# ============================================================================
# DEVELOPMENT
# ============================================================================

start:
	@echo "🚀 Starting development server..."
	cd server && npm run dev

stop:
	@echo "⏹️  Stopping servers..."
	@pkill -f "node server.js" || true
	@pkill -f "nodemon" || true
	@echo "✅ Servers stopped"

restart: stop start

logs:
	@echo "📋 Viewing server logs..."
	@tail -f server/logs/app.log || echo "No logs found"

# ============================================================================
# DATABASE OPERATIONS
# ============================================================================

db-migrate:
	@echo "📊 Creating database migration..."
	@read -p "Migration name: " name; \
	cd server && npx prisma migrate dev --name $$name

db-reset:
	@echo "⚠️  WARNING: This will delete all data!"
	@read -p "Are you sure? (yes/no): " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		cd server && npx prisma migrate reset; \
	else \
		echo "❌ Cancelled"; \
	fi

db-studio:
	@echo "🎨 Opening Prisma Studio..."
	cd server && npx prisma studio

db-seed:
	@echo "🌱 Seeding database..."
	cd server && npm run seed

db-backup:
	@echo "💾 Backing up database..."
	@mkdir -p backups
	@pg_dump dreambig_blog > backups/db_backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "✅ Backup created in backups/ directory"

db-restore:
	@echo "⚠️  WARNING: This will overwrite current database!"
	@ls -1 backups/*.sql
	@read -p "Enter backup filename: " file; \
	psql dreambig_blog < backups/$$file
	@echo "✅ Database restored"

# ============================================================================
# TESTING
# ============================================================================

test:
	@echo "🧪 Running tests..."
	cd server && npm test

test-api:
	@echo "🧪 Testing API endpoints..."
	@./scripts/test-api.sh

health:
	@echo "🏥 Checking system health..."
	@./scripts/health-check.sh

# ============================================================================
# BUILD
# ============================================================================

build: build-server build-client

build-server:
	@echo "🔨 Building server for production..."
	cd server && npm install --production
	cd server && npx prisma generate
	@echo "✅ Server build complete"

build-client:
	@echo "🔨 Building client for production..."
	cd client && npm run build
	@echo "✅ Client build complete"

# ============================================================================
# DEPLOYMENT
# ============================================================================

deploy-prepare:
	@echo "🚀 Preparing for deployment..."
	@./scripts/deploy-prepare.sh

deploy:
	@echo "🚀 Deploying to production..."
	@./scripts/deploy.sh

deploy-rollback:
	@echo "⏪ Rolling back deployment..."
	@./scripts/deploy-rollback.sh

# ============================================================================
# UTILITY
# ============================================================================

clean:
	@echo "🧹 Cleaning up..."
	rm -rf server/node_modules
	rm -rf client/node_modules
	rm -rf client/dist
	@echo "✅ Cleanup complete"

status:
	@echo "📊 System Status"
	@echo "=================="
	@echo "Server: $$(lsof -i :5001 > /dev/null 2>&1 && echo '✅ Running' || echo '❌ Stopped')"
	@echo "PostgreSQL: $$(pg_isready > /dev/null 2>&1 && echo '✅ Running' || echo '❌ Stopped')"
	@echo "Disk Usage: $$(df -h . | awk 'NR==2 {print $$5}')"
	@echo "Memory: $$(free -h | awk 'NR==2 {print $$3 "/" $$2}')"
