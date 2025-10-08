# n8n Demo - Quick Start Guide

Get your n8n demo environment up and running in minutes!

**Quick Navigation:** [Main Demo README](README.md) | [Detailed Setup](SETUP_GUIDE.md) | [Credentials Guide](CREDENTIALS_GUIDE.md) | [Workflows](DEMO_WORKFLOWS.md) | [Back to Repository](../../README.md)

## Prerequisites

- Docker and Docker Compose installed
- 8GB RAM recommended
- Ports available: 5678 (n8n), 1025 (SMTP), 8025 (MailHog UI), 5432 (PostgreSQL), 6379 (Redis), 27017 (MongoDB), 9200 (Elasticsearch), 9090 (Prometheus), 3000 (Grafana)

## One-Command Setup

```bash
chmod +x setup-demo.sh && ./setup-demo.sh
```

That's it! The script will:

1. Create `.env` file from template
2. Start all services (n8n, PostgreSQL, Redis, MongoDB, Elasticsearch, Prometheus, Grafana, MailHog, Datadog Agent)
3. Create database tables
4. Create credentials from environment variables
5. Import 6 demo workflows
6. Activate all workflows automatically

Access n8n at: **http://localhost:5678**

## Adding Real API Keys (Optional)

For live data in workflows, add your API keys to `.env`:

```bash
# Edit .env file
nano .env

# Add your keys:
OPENWEATHER_API_KEY=your_key_here
NEWS_API_KEY=your_key_here
SLACK_BOT_OAUTH_TOKEN=xoxb-your-token-here
```

Then create credentials:

```bash
./scripts/create-credentials-from-env.sh
```

### Where to Get Free API Keys

| Service     | URL                            | Free Tier                      |
| ----------- | ------------------------------ | ------------------------------ |
| OpenWeather | https://openweathermap.org/api | 60 calls/min, 1M calls/month   |
| News API    | https://newsapi.org/           | 100 requests/day               |
| Slack Bot   | https://api.slack.com/apps     | Unlimited (requires workspace) |

## What's Included

### Services

- **n8n** (localhost:5678) - Workflow automation platform
- **MailHog** (localhost:8025) - Email testing (SMTP: 1025)
- **PostgreSQL** (localhost:5432) - Primary database
- **Redis** (localhost:6379) - Cache and queue
- **MongoDB** (localhost:27017) - Document storage
- **Elasticsearch** (localhost:9200) - Search and analytics
- **Datadog Agent** - Monitoring and observability
- **Prometheus** (localhost:9090) - Metrics collection
- **Grafana** (localhost:3000) - Metrics visualization

### Demo Workflows

1. **Weather Monitor** - Fetches weather data every 5 minutes
2. **System Health Check** - Monitors service health every 2 minutes
3. **News Aggregator** - Collects tech news every 15 minutes
4. **Crypto Price Tracker** - Tracks cryptocurrency prices every minute
5. **Webhook Logger** - Logs incoming webhook data
6. **File Processor** - Processes uploaded files

All workflows are **automatically activated** and start generating data immediately!

## Common Commands

### View Logs

```bash
# All services
docker compose logs -f

# Just n8n
docker compose logs -f n8n

# Just PostgreSQL
docker compose logs -f postgres
```

### Restart Services

```bash
# All services
docker compose restart

# Just n8n
docker compose restart n8n
```

### Stop Everything

```bash
docker compose down
```

### Stop and Remove Data

```bash
docker compose down -v
```

### Check Service Status

```bash
docker compose ps
```

## Accessing Services

### n8n Web Interface

```
URL: http://localhost:5678
First time: Create your admin account
```

### Grafana Dashboard

```
URL: http://localhost:3000
Username: admin
Password: admin (change on first login)
```

### Prometheus

```
URL: http://localhost:9090
No authentication required
```

### PostgreSQL

```bash
# Connect via psql
docker compose exec postgres psql -U n8n -d n8n

# View tables
\dt

# Query workflow data
SELECT * FROM weather_data LIMIT 10;
```

### Redis

```bash
# Connect via redis-cli
docker compose exec redis redis-cli

# View keys
KEYS *

# Get value
GET key_name
```

### MongoDB

```bash
# Connect via mongosh
docker compose exec mongodb mongosh -u admin -p password

# List databases
show dbs

# Use database
use demo

# List collections
show collections
```

## Verifying Everything Works

### 1. Check n8n is Running

```bash
curl http://localhost:5678
```

Should return HTML content.

### 2. List Workflows

```bash
docker compose exec n8n n8n list:workflow
```

Should show 6 workflows, all active.

### 3. Check Database Tables

```bash
docker compose exec -T postgres psql -U n8n -d n8n -c "\dt"
```

Should show 6 tables: `weather_data`, `system_health`, `news_articles`, `crypto_prices`, `webhook_logs`, `file_processing_logs`.

### 4. Verify Data Generation

Wait a few minutes, then check:

```bash
# Check weather data
docker compose exec -T postgres psql -U n8n -d n8n -c "SELECT COUNT(*) FROM weather_data;"

# Check system health
docker compose exec -T postgres psql -U n8n -d n8n -c "SELECT COUNT(*) FROM system_health;"

# Check crypto prices
docker compose exec -T postgres psql -U n8n -d n8n -c "SELECT COUNT(*) FROM crypto_prices;"
```

Should show increasing counts as workflows run.

## Troubleshooting

### Port Already in Use

If you get "port already allocated" errors:

```bash
# Check what's using the port
lsof -i :5678

# Either stop that service or change the port in .env
HOST_PORT=5679
```

### n8n Won't Start

```bash
# Check logs
docker compose logs n8n

# Common issues:
# - Insufficient memory: Increase Docker memory limit
# - Permission issues: Check file permissions
# - Database not ready: Wait longer for PostgreSQL
```

### Workflows Not Running

```bash
# Check workflow status
docker compose exec n8n n8n list:workflow

# Activate all workflows
docker compose exec n8n n8n update:workflow --all --active=true

# Check n8n logs for errors
docker compose logs -f n8n
```

### No Data in Database

```bash
# Check if tables exist
docker compose exec -T postgres psql -U n8n -d n8n -c "\dt"

# If tables don't exist, create them
docker compose exec -T postgres psql -U n8n -d n8n < scripts/create-database-tables.sql

# Check workflow execution history in n8n UI
# Go to http://localhost:5678 → Executions
```

### Credentials Not Working

```bash
# Re-create credentials from .env
./scripts/create-credentials-from-env.sh

# Or create manually via n8n UI
# Go to Settings → Credentials → Add Credential
```

## Next Steps

1. **Explore n8n UI** - Browse workflows and execution history
2. **Customize Workflows** - Modify workflows to suit your needs
3. **Add Real API Keys** - Get live data from external services
4. **Create New Workflows** - Build your own automation workflows
5. **Set Up Monitoring** - Configure Grafana dashboards
6. **Integrate with Datadog** - Connect n8n metrics to Datadog

## Additional Documentation

- [README.md](README.md) - Full documentation
- [CREDENTIALS_GUIDE.md](CREDENTIALS_GUIDE.md) - Credential management
- [DEMO_WORKFLOWS.md](DEMO_WORKFLOWS.md) - Workflow details
- [SETUP_GUIDE.md](SETUP_GUIDE.md) - Detailed setup instructions
- [API_REFERENCE.md](API_REFERENCE.md) - n8n CLI and API reference

## Tips

- **Backup workflows**: `docker compose exec n8n n8n export:workflow --all --output=/tmp/backup.json`
- **Monitor resources**: `docker stats`
- **Clean up logs**: `docker compose logs --tail=100`
- **Update n8n**: `docker compose pull && docker compose up -d`

## You're Ready!

Your n8n demo environment is now running with:

- 6 active workflows generating data
- Full database stack (PostgreSQL, Redis, MongoDB)
- Search and analytics (Elasticsearch)
- Monitoring (Prometheus + Grafana)
- Automated credential management

Happy automating!
