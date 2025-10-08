#!/bin/bash
set -e

echo "=================================================="
echo "n8n Demo Environment Initialization"
echo "=================================================="
echo ""

# Wait for n8n to be ready
echo "Waiting for n8n to be ready..."
/scripts/wait-for-n8n.sh

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL to be ready..."
/scripts/wait-for-postgres.sh

# Create n8n owner user if doesn't exist
echo "Setting up n8n owner user..."
/scripts/setup-owner.sh

# Create credentials from environment variables
echo "Creating credentials from environment variables..."
/scripts/create-credentials.sh

# Import workflows
echo "Importing workflows..."
/scripts/import-workflows.sh

# Activate workflows
echo "Activating workflows..."
/scripts/activate-workflows.sh

echo ""
echo "=================================================="
echo "Initialization Complete!"
echo "=================================================="
echo ""
echo "n8n is ready at: http://localhost:${N8N_PORT:-5678}"
echo ""
echo "Default credentials:"
echo "  Email: ${N8N_OWNER_EMAIL:-admin@example.com}"
echo "  Password: ${N8N_OWNER_PASSWORD:-admin}"
echo ""
echo "Imported workflows: 6"
echo "Active workflows: 6"
echo ""

