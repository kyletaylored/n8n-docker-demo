# n8n Demo Environment - Complete Setup Guide

## Automated Setup (Recommended)

The setup script now provides **fully automated** workflow and credential import using the n8n CLI.

### Quick Start

```bash
./setup-demo.sh
```

### What the Script Does

1. **Environment Setup**

   - Creates `.env` file from template
   - Sets up directory structure and permissions
   - Starts all Docker services

2. **Database Initialization**

   - Waits for PostgreSQL to be ready
   - Creates all necessary database tables
   - Sets up proper indexes and permissions

3. **n8n Configuration**

   - Creates demo user: `demo@example.com` / `demo123`
   - Creates "Demo Workflows" project
   - Imports all credentials automatically
   - Imports all 6 workflows using `n8n import:workflow --separate`
   - Activates all workflows automatically

4. **Service Health Checks**
   - Verifies all services are running
   - Provides access URLs and credentials
   - Shows expected data generation rates

## n8n CLI Commands Used

### Project Management

```bash
# Create demo user
n8n user:create --email=demo@example.com --firstName=Demo --lastName=User --password=demo123

# Create demo project
n8n project:create --name="Demo Workflows"
```

### Import Operations

```bash
# Import credentials
n8n import:credentials --input=/home/node/.n8n/credentials/demo-credentials.json --projectId=$PROJECT_ID

# Import all workflows from directory
n8n import:workflow --separate --input=/home/node/.n8n/workflows/ --projectId=$PROJECT_ID

# Activate workflows
n8n workflow:activate --id=$WORKFLOW_ID
```

### Management Commands

```bash
# List workflows
n8n workflow:list

# List projects
n8n project:list

# List users
n8n user:list
```

## Pre-configured Credentials

The following credentials are automatically imported:

### Database Connections

- **PostgreSQL**: `postgres:5432` (user: n8n, password: n8n)
- **Redis**: `redis:6379` (database: 0)
- **MongoDB**: `mongodb://admin:password@mongodb:27017/demo`
- **Elasticsearch**: `http://elasticsearch:9200`

### API Credentials (Optional)

- **Slack**: Placeholder token (needs manual configuration)
- **OpenWeatherMap**: Uses demo key by default
- **NewsAPI**: Uses demo key by default

## Automated Workflow Import

All 6 workflows are imported and activated automatically:

1. **Weather Monitor** (`01-weather-monitor.json`)
2. **System Health Check** (`02-system-health-check.json`)
3. **News Aggregator** (`03-news-aggregator.json`)
4. **Crypto Price Tracker** (`04-crypto-price-tracker.json`)
5. **Webhook Logger** (`05-webhook-logger.json`)
6. **File Processor** (`06-file-processor.json`)

## ️ Database Schema

The setup automatically creates all necessary tables:

### Core Tables

- `weather_data`, `weather_metrics`
- `health_checks`
- `news_articles`, `news_metrics`
- `crypto_prices`, `crypto_summary`
- `webhook_logs`, `webhook_events`, `webhook_metrics`
- `file_metadata`, `file_metrics`

### Features

- Proper indexes for performance
- Timestamp-based partitioning ready
- JSONB support for flexible data
- Auto-incrementing primary keys

## Manual Import (Backup Option)

If automatic import fails, use the manual script:

```bash
./scripts/manual-import.sh
```

Options available:

1. Import all workflows
2. Import credentials only
3. Import specific workflow
4. Create demo user and project
5. Activate all workflows

## Expected Results

### Immediate Data Generation

- Workflows start running immediately after activation
- Health checks every 5 minutes
- Crypto prices every 15 minutes
- News every 30 minutes
- Weather every hour
- Files every 2 hours

### Daily Data Volume

- **500-1000** database records
- **2000-5000** metrics points
- **50-100** Slack notifications
- **Multiple data types** (time-series, events, logs)

## Access Information

### Web Interfaces

- **n8n**: http://localhost:5678 (demo@example.com / demo123)
- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000 (admin / admin)

### API Endpoints

- **Webhook**: http://localhost:5678/webhook/webhook-logger
- **n8n API**: http://localhost:5678/api/v1/
- **Prometheus API**: http://localhost:9090/api/v1/

### Database Access

```bash
# PostgreSQL
docker compose exec postgres psql -U n8n -d n8n

# MongoDB
docker compose exec mongodb mongosh --username admin --password password

# Redis
docker compose exec redis redis-cli
```

## ️ Troubleshooting

### Common Issues

1. **Import Failures**

   - Check n8n logs: `docker compose logs n8n`
   - Verify file permissions: `ls -la workflows/ credentials/`
   - Use manual import script: `./scripts/manual-import.sh`

2. **Database Connection Issues**

   - Check PostgreSQL status: `docker compose ps postgres`
   - Verify credentials in environment
   - Check network connectivity

3. **Workflow Not Running**
   - Check workflow activation status in n8n UI
   - Verify cron schedules
   - Check for credential issues

### Validation Commands

```bash
# Check all services
docker compose ps

# Check workflow status
docker compose exec n8n n8n workflow:list

# Check database tables
docker compose exec postgres psql -U n8n -d n8n -c "\dt"

# Test webhook
curl -X POST http://localhost:5678/webhook/webhook-logger \
  -H "Content-Type: application/json" \
  -d '{"test": "data", "timestamp": "'$(date -Iseconds)'"}'
```

## Integration Testing

This environment is perfect for:

### Datadog Agent Testing

- Rich metrics from multiple sources
- Time-series data with realistic patterns
- Event data from webhooks and workflows
- Log data from application processing

### Monitoring Validation

- Health check patterns
- Performance metrics
- Error rate monitoring
- Business metric tracking

### Development Workflows

- API integration patterns
- Database interaction examples
- Error handling demonstrations
- Notification system testing

## Additional Resources

- **Workflow Documentation**: `DEMO_WORKFLOWS.md`
- **Manual Import Guide**: `scripts/manual-import.sh`
- **Database Schema**: `scripts/create-database-tables.sql`
- **Environment Configuration**: `env.example`

This automated setup provides a complete, production-ready n8n environment with realistic data generation for comprehensive integration testing and development.
