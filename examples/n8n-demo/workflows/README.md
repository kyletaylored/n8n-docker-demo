# n8n Demo Workflows

This directory contains 6 production-ready n8n workflows that generate realistic data for Datadog integration testing, monitoring, and learning. All workflows are automatically imported and activated during setup.

**Quick Navigation:** [Demo README](../README.md) | [Workflow Details](../DEMO_WORKFLOWS.md) | [Quick Start](../QUICK_START.md) | [Credentials](../CREDENTIALS_GUIDE.md) | [Back to Repository](../../../README.md)

## Purpose

These workflows serve multiple purposes:

1. **Datadog Integration Testing** - Generate metrics, logs, and events for testing integrations
2. **Learning n8n** - Explore different workflow patterns and node types
3. **Demo Data** - Create realistic data for demonstrations
4. **Monitoring Examples** - Show how to monitor various services and APIs

Part of the [n8n Demo Environment](../README.md).

## Workflow Categories

### 1. **Scheduled Workflows** (Cron-based)

- **Weather Monitor** - Fetches weather data every hour
- **System Health Check** - Monitors system resources every 5 minutes
- **News Aggregator** - Collects news headlines every 30 minutes
- **Crypto Price Tracker** - Tracks cryptocurrency prices every 15 minutes

### 2. **Event-Driven Workflows**

- **Webhook Logger** - Logs incoming webhook data
- **File Processor** - Processes uploaded files
- **Email Notifier** - Sends notifications based on triggers

### 3. **Data Collection Workflows**

- **API Data Collector** - Collects data from public APIs
- **Database Sync** - Syncs data between services
- **Metrics Aggregator** - Aggregates metrics from multiple sources

## Supporting Services

The docker compose setup includes these services to support the workflows:

- **Redis** - For caching and message queuing
- **PostgreSQL** - For data storage
- **MongoDB** - For document storage
- **Elasticsearch** - For search and analytics
- **Prometheus** - For metrics collection
- **Grafana** - For visualization

## Quick Start

### Automated Setup (Recommended)

Run the setup script from the parent directory:

```bash
cd ..
./setup-demo.sh
```

This will:

- Import all 6 workflows automatically
- Activate all workflows
- Create necessary credentials
- Set up database tables
- Start data generation immediately

### Manual Import

If you prefer manual control:

```bash
# Import all workflows
docker compose exec n8n n8n import:workflow --separate --input=/home/node/.n8n/workflows/

# Activate all workflows
docker compose exec n8n n8n update:workflow --all --active=true

# List workflows to verify
docker compose exec n8n n8n list:workflow
```

Access n8n at: **http://localhost:5678**

## Workflow Details

### Weather Monitor

- **Trigger:** Cron (every hour)
- **Actions:** Fetches weather data from OpenWeatherMap API
- **Data Generated:** Weather metrics, location data, temperature trends

### System Health Check

- **Trigger:** Cron (every 5 minutes)
- **Actions:** Monitors system resources, checks service health
- **Data Generated:** CPU usage, memory usage, disk space, service status

### News Aggregator

- **Trigger:** Cron (every 30 minutes)
- **Actions:** Collects news from NewsAPI
- **Data Generated:** News headlines, categories, sentiment analysis

### Crypto Price Tracker

- **Trigger:** Cron (every 15 minutes)
- **Actions:** Fetches cryptocurrency prices from CoinGecko API
- **Data Generated:** Price data, market cap, volume, price changes

### Webhook Logger

- **Trigger:** Webhook
- **Actions:** Logs incoming webhook data to database
- **Data Generated:** Webhook logs, request data, response times

### File Processor

- **Trigger:** File upload
- **Actions:** Processes uploaded files, extracts metadata
- **Data Generated:** File metadata, processing logs, file statistics

## Data Generation

These workflows will generate:

- **Metrics:** System performance, API response times, error rates
- **Logs:** Application logs, error logs, access logs
- **Events:** User actions, system events, business events
- **Data:** Structured data for analysis and reporting

## Monitoring

All workflows include monitoring capabilities:

- **Error tracking** - Logs and alerts on failures
- **Performance metrics** - Response times, throughput
- **Data quality** - Validation and quality checks
- **Health checks** - Service availability monitoring

## Customization

Each workflow can be customized:

- **Scheduling** - Adjust cron schedules
- **Data sources** - Change APIs or data sources
- **Processing logic** - Modify data processing steps
- **Output format** - Change data output format

## Integration with Datadog

These workflows generate data perfect for Datadog monitoring:

### Metrics to Track

- **Workflow Execution Count** - Total executions per workflow
- **Success/Failure Rate** - Percentage of successful executions
- **Execution Duration** - Time taken for each workflow
- **API Response Times** - External API latency
- **Database Query Times** - PostgreSQL, Redis, MongoDB performance
- **Error Rates** - Failed executions and error types

### Building a Datadog Integration

See the parent repository for guidance:

- **[CLAUDE.md](../../../CLAUDE.md)** - Guide for building an n8n Datadog integration
- **[HTTP API Example](../../http-api/)** - Example integration code
- **[Best Practices](../../../documentation/best-practices.md)** - Development guidelines

## Troubleshooting

### Workflows Not Running

```bash
# Check workflow status
docker compose exec n8n n8n list:workflow

# Activate all workflows
docker compose exec n8n n8n update:workflow --all --active=true

# Check for errors
docker compose logs -f n8n
```

### API Authentication Errors

```bash
# Create credentials from environment variables
cd ..
./scripts/create-credentials-from-env.sh

# Or add API keys manually in n8n UI
# Settings → Credentials → Add Credential
```

### No Data in Database

```bash
# Check if tables exist
docker compose exec -T postgres psql -U n8n -d n8n -c "\dt"

# Recreate tables if needed
docker compose exec -T postgres psql -U n8n -d n8n < ../scripts/create-database-tables.sql

# Check workflow execution history in n8n UI
```

### Rate Limiting Issues

If you hit API rate limits:

1. **Adjust Schedules** - Reduce workflow frequency
2. **Use Demo Keys** - Some workflows work without API keys
3. **Add Delays** - Add wait nodes between API calls

## Additional Resources

- **[Demo Workflows Guide](../DEMO_WORKFLOWS.md)** - Detailed workflow documentation
- **[Credentials Guide](../CREDENTIALS_GUIDE.md)** - API key setup
- **[Quick Start](../QUICK_START.md)** - Fast setup guide
- **[Main README](../README.md)** - Complete documentation

## What's Next?

1. **Explore Workflows** - Open workflows in n8n UI and examine nodes
2. **Check Execution History** - View successful and failed executions
3. **Query Database** - See data generated by workflows
4. **Customize Workflows** - Modify schedules, add nodes, change logic
5. **Create New Workflows** - Build your own automation workflows
6. **Monitor with Datadog** - Build an integration to track metrics

---

**Need help?** See the [parent README](../README.md) or [troubleshooting guide](../SETUP_GUIDE.md#troubleshooting).
