#!/bin/bash
# Creates the database, loads schema and seed data

DB_NAME="sysdesign_loadtest"

echo "Creating database: $DB_NAME"
createdb $DB_NAME 2>/dev/null || echo "Database already exists, continuing..."

echo "Loading schema..."
psql $DB_NAME -f schema.sql

echo "Seeding data (this takes ~30-60 seconds)..."
psql $DB_NAME -f seed.sql

echo ""
echo "Done. Connect with:"
echo "  psql $DB_NAME"
echo ""
echo "Then run queries from queries.sql step by step."
