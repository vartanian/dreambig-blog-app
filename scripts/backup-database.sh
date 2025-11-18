#!/bin/bash
# Database Backup Script
# Automatically backs up PostgreSQL database with rotation

set -e

# Configuration
DB_NAME="dreambig_blog"
DB_USER="${DB_USER:-vartanian}"
BACKUP_DIR="${BACKUP_DIR:-./backups/database}"
RETENTION_DAYS=30
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${DB_NAME}_${DATE}.sql"

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}💾 Database Backup Utility${NC}"
echo "============================"
echo ""

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# Check if database exists
echo "🔍 Checking database..."
if ! psql -U "$DB_USER" -lqt | cut -d \| -f 1 | grep -qw "$DB_NAME"; then
    echo -e "${RED}❌ Database '$DB_NAME' not found${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Database found${NC}"

# Perform backup
echo ""
echo "📦 Creating backup..."
if pg_dump -U "$DB_USER" "$DB_NAME" > "$BACKUP_DIR/$BACKUP_FILE" 2>/dev/null; then
    echo -e "${GREEN}✅ Backup created: $BACKUP_FILE${NC}"
else
    echo -e "${RED}❌ Backup failed${NC}"
    exit 1
fi

# Compress backup
echo "🗜️  Compressing backup..."
if gzip "$BACKUP_DIR/$BACKUP_FILE"; then
    BACKUP_FILE="${BACKUP_FILE}.gz"
    echo -e "${GREEN}✅ Backup compressed: $BACKUP_FILE${NC}"
else
    echo -e "${YELLOW}⚠️  Compression failed, keeping uncompressed backup${NC}"
fi

# Get backup size
BACKUP_SIZE=$(du -h "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
echo "📊 Backup size: $BACKUP_SIZE"

# Clean old backups
echo ""
echo "🧹 Cleaning old backups (older than $RETENTION_DAYS days)..."
DELETED_COUNT=$(find "$BACKUP_DIR" -name "*.sql.gz" -mtime +$RETENTION_DAYS -type f -delete -print | wc -l)
echo "🗑️  Deleted $DELETED_COUNT old backup(s)"

# List current backups
echo ""
echo "📚 Current backups:"
ls -lh "$BACKUP_DIR"/*.sql.gz 2>/dev/null | awk '{print "  " $9 " (" $5 ")"}'

# Summary
echo ""
echo "============================"
echo -e "${GREEN}✅ Backup completed successfully!${NC}"
echo ""
echo "Backup location: $BACKUP_DIR/$BACKUP_FILE"
echo "To restore: gunzip < $BACKUP_DIR/$BACKUP_FILE | psql -U $DB_USER $DB_NAME"
