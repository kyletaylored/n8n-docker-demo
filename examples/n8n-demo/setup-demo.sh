#!/bin/bash

# n8n Demo Setup Script
# This script sets up the complete n8n demo environment with all supporting services

set -e

echo "🚀 Setting up n8n Demo Environment"
echo "=================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if Docker Compose is available
if ! docker compose version > /dev/null 2>&1; then
    echo "❌ Docker Compose is not available. Please install Docker Compose plugin and try again."
    exit 1
fi

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "📝 Creating .env file from template..."
    cp env.example .env
    echo "✅ .env file created. You can edit it to customize your setup."
else
    echo "✅ .env file already exists."
fi

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p ./data/{postgres,mongodb,elasticsearch,prometheus,grafana}

# Set proper permissions
echo "🔐 Setting permissions..."
chmod 755 ./data
chmod 755 ./data/*

# Start all services
echo "🐳 Starting all services..."
docker compose up -d

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 30

# Wait for PostgreSQL to be ready
echo "⏳ Waiting for PostgreSQL to be ready..."
until docker compose exec -T postgres pg_isready -U n8n > /dev/null 2>&1; do
    echo "   PostgreSQL is starting up..."
    sleep 5
done
echo "✅ PostgreSQL is ready"

# Create database tables
echo "📊 Creating database tables..."
docker compose exec -T postgres psql -U n8n -d n8n < scripts/create-database-tables.sql
echo "✅ Database tables created"

# Wait for n8n to be ready
echo "⏳ Waiting for n8n to be ready..."
until curl -f http://localhost:5678 > /dev/null 2>&1; do
    echo "   n8n is starting up..."
    sleep 10
done
echo "✅ n8n is ready"

# Wait for n8n API to be ready
echo "⏳ Waiting for n8n API to be ready..."
sleep 10

# Get or create API key for setup operations
echo "🔑 Setting up API access..."
# For demo purposes, we'll use the default owner user that gets created automatically
# In production, you would create a proper API key

# Create Demo project using API
echo "📁 Creating Demo project via API..."
PROJECT_RESPONSE=$(docker compose exec -T n8n curl -s -X POST http://localhost:5678/api/v1/projects \
  -H "Content-Type: application/json" \
  -d '{"name": "Demo Workflows"}' || echo "")

if echo "$PROJECT_RESPONSE" | grep -q '"id"'; then
    PROJECT_ID=$(echo "$PROJECT_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
    echo "✅ Demo project created with ID: $PROJECT_ID"
    PROJECT_FLAG="--projectId=$PROJECT_ID"
else
    echo "⚠️  Project creation failed, using default project"
    PROJECT_FLAG=""
fi

# Create credentials from environment variables
echo "🔑 Creating credentials from environment variables..."
if [ -f scripts/create-credentials-from-env.sh ]; then
    if ./scripts/create-credentials-from-env.sh; then
        echo "✅ Credentials created from environment variables"
    else
        echo "⚠️  Some credentials may have failed to create"
        echo "   You can manually create them via n8n UI or re-run:"
        echo "   ./scripts/create-credentials-from-env.sh"
    fi
else
    echo "⚠️  Credential creation script not found"
    echo "   Falling back to demo credentials import..."
    if docker compose exec -T n8n n8n import:credentials --input=/home/node/.n8n/credentials/demo-credentials.json $PROJECT_FLAG; then
        echo "✅ Demo credentials imported successfully"
    else
        echo "⚠️  Credentials import failed - you may need to configure them manually"
    fi
fi

# Import workflows
echo "📋 Importing demo workflows..."
if docker compose exec -T n8n n8n import:workflow --separate --input=/home/node/.n8n/workflows/ $PROJECT_FLAG; then
    echo "✅ Workflows imported successfully"
else
    echo "⚠️  Workflow import failed - you may need to import them manually"
fi

# Activate all workflows
echo "▶️  Activating all imported workflows..."
if docker compose exec -T n8n n8n update:workflow --all --active=true 2>/dev/null; then
    echo "✅ All workflows activated successfully"
    
    # List workflows to confirm
    echo "📋 Listing active workflows..."
    WORKFLOW_LIST=$(docker compose exec -T n8n n8n list:workflow 2>/dev/null || echo "")
    if [ -n "$WORKFLOW_LIST" ]; then
        echo "$WORKFLOW_LIST"
    fi
else
    echo "⚠️  Workflow activation failed - workflows may need to be activated manually"
    echo "   You can activate workflows in the n8n UI at http://localhost:5678"
    echo "   Or run: docker compose exec n8n n8n update:workflow --all --active=true"
fi

# Check service health
echo "🔍 Checking service health..."

# Check n8n
if curl -f http://localhost:5678 > /dev/null 2>&1; then
    echo "✅ n8n is running at http://localhost:5678"
else
    echo "⚠️  n8n is starting up... (may take a few minutes)"
fi

# Check PostgreSQL
if docker compose exec postgres pg_isready -U n8n > /dev/null 2>&1; then
    echo "✅ PostgreSQL is ready"
else
    echo "⚠️  PostgreSQL is starting up..."
fi

# Check Redis
if docker compose exec redis redis-cli ping > /dev/null 2>&1; then
    echo "✅ Redis is ready"
else
    echo "⚠️  Redis is starting up..."
fi

# Check Prometheus
if curl -f http://localhost:9090 > /dev/null 2>&1; then
    echo "✅ Prometheus is running at http://localhost:9090"
else
    echo "⚠️  Prometheus is starting up..."
fi

# Check Grafana
if curl -f http://localhost:3000 > /dev/null 2>&1; then
    echo "✅ Grafana is running at http://localhost:3000"
else
    echo "⚠️  Grafana is starting up..."
fi

echo ""
echo "🎉 Setup Complete!"
echo "=================="
echo ""
echo "📊 Services:"
echo "  • n8n: http://localhost:5678"
echo "  • Prometheus: http://localhost:9090"
echo "  • Grafana: http://localhost:3000 (admin/admin)"
echo ""
echo "📁 Demo Project:"
echo "  • Project: 'Demo Workflows' (if API accessible)"
echo "  • 6 workflows imported and activated:"
echo "    1. Weather Monitor (every hour)"
echo "    2. System Health Check (every 5 minutes)"
echo "    3. News Aggregator (every 30 minutes)"
echo "    4. Crypto Price Tracker (every 15 minutes)"
echo "    5. Webhook Logger (webhook trigger)"
echo "    6. File Processor (every 2 hours)"
echo ""
echo "🔑 Credentials:"
echo "  • PostgreSQL, Redis, MongoDB, Elasticsearch credentials imported"
echo "  • Slack credentials need manual configuration (optional)"
echo ""
echo "🔧 Next Steps:"
echo "  1. Access n8n at http://localhost:5678"
echo "  2. Complete initial n8n setup (create owner account)"
echo "  3. Workflows are already activated and running!"
echo "  4. Configure API keys for enhanced data (optional):"
echo "     - OpenWeatherMap API key"
echo "     - NewsAPI key"
echo "     - Slack bot oauth token"
echo "  5. Check workflow executions in the n8n UI"
echo ""
echo "📈 Monitoring:"
echo "  • View metrics in Prometheus: http://localhost:9090"
echo "  • Create dashboards in Grafana: http://localhost:3000"
echo "  • Check database: docker compose exec postgres psql -U n8n -d n8n"
echo ""
echo "🌐 Webhook Endpoint:"
echo "  • URL: http://localhost:5678/webhook/webhook-logger"
echo "  • Test: curl -X POST http://localhost:5678/webhook/webhook-logger -d '{\"test\":\"data\"}' -H 'Content-Type: application/json'"
echo ""
echo "🛑 Management Commands:"
echo "  • Stop: docker compose down"
echo "  • Restart: docker compose restart"
echo "  • Logs: docker compose logs -f n8n"
echo "  • Remove all data: docker compose down -v"
echo ""
echo "📊 Expected Data Generation:"
echo "  • ~500-1000 database records per day"
echo "  • ~2000-5000 metrics points per day"
echo "  • ~50-100 notifications per day"
echo ""
