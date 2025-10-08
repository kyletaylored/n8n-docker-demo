# n8n Demo Environment

A complete n8n workflow automation environment with monitoring, databases, and demo workflows. Perfect for testing Datadog integrations, learning n8n, or demonstrating workflow automation capabilities.

**Quick Navigation:** [Quick Start](QUICK_START.md) | [Setup Guide](SETUP_GUIDE.md) | [Credentials](CREDENTIALS_GUIDE.md) | [Workflows](DEMO_WORKFLOWS.md) | [API Reference](API_REFERENCE.md) | [Back to Main](../../README.md)

## Purpose

This demo environment serves multiple purposes:

1. **Datadog Integration Testing** - Generate realistic workflow data for building and testing Datadog integrations
2. **n8n Learning** - Explore workflow automation with 6 working example workflows
3. **Development Environment** - Local n8n setup with full monitoring stack
4. **Demo Platform** - Showcase workflow automation and monitoring capabilities

Part of the [n8n Integration Development Repository](../../README.md).

## Files

- `env.example` - Environment variables template
- `docker-compose.yml` - Docker Compose configuration with all services
- `init-container/` - Automated initialization container
- `README.md` - This documentation
- `CREDENTIALS_GUIDE.md` - Comprehensive credentials management guide
- `DEMO_WORKFLOWS.md` - Demo workflows documentation
- `SETUP_GUIDE.md` - Detailed setup instructions
- `API_REFERENCE.md` - n8n CLI and API reference

## Quick Start

### Automated Setup (Recommended)

The environment uses an **init container** for zero-configuration setup:

```bash
# 1. Copy and configure environment variables
cp env.example .env

# Edit .env and set required variables:
# - N8N_API_KEY (generate a secure random string)
# - N8N_OWNER_EMAIL and N8N_OWNER_PASSWORD
# - Optional: OPENWEATHER_API_KEY, NEWS_API_KEY, SLACK_OAUTH_TOKEN

# 2. Start the environment (init container runs automatically)
docker compose up -d

# 3. Monitor initialization progress
docker compose logs -f n8n-init

# 4. Access n8n when ready (~30 seconds)
open http://localhost:5678
```

The **init container automatically**:

- Creates the owner user
- Creates credentials from environment variables
- Imports all 6 demo workflows
- Patches workflows with API keys (e.g., adds OpenWeather API key as query parameter)
- Activates all workflows

**See:** [Init Container Documentation](init-container/README.md)

### Manual Setup

If you prefer manual control or need to troubleshoot:

1. Copy the environment file:

   ```bash
   cp env.example .env
   ```

2. Edit `.env` and configure required variables

3. Start only the core services (skip init container):

   ```bash
   docker compose up -d postgres redis n8n
   ```

4. Run initialization manually:

   ```bash
   docker compose run --rm n8n-init
   ```

## Credentials Management

### API Keys

The demo workflows can use real API keys for live data. Edit your `.env` file:

```bash
# Get free API keys from:
# - OpenWeather: https://openweathermap.org/api
# - News API: https://newsapi.org/
# - Slack: https://api.slack.com/apps

OPENWEATHER_API_KEY=your_actual_key_here
NEWS_API_KEY=your_actual_key_here
SLACK_BOT_OAUTH_TOKEN=xoxb-your-actual-token-here
```

### Creating Credentials

Run the credential creation script:

```bash
./scripts/create-credentials-from-env.sh
```

This will automatically create n8n credentials for:

- OpenWeather API (if key provided)
- News API (if key provided)
- Slack Bot (if token provided)
- PostgreSQL (auto-configured)
- Redis (auto-configured)
- MongoDB (auto-configured)

For detailed instructions, see [CREDENTIALS_GUIDE.md](CREDENTIALS_GUIDE.md)

## Environment Variables

### n8n Configuration

| Variable                                | Default                   | Description                       |
| --------------------------------------- | ------------------------- | --------------------------------- |
| `CONTAINER_NAME`                        | `n8n`                     | Docker container name             |
| `HOST_PORT`                             | `5678`                    | Host port to expose               |
| `PORT`                                  | `5678`                    | Container port                    |
| `GENERIC_TIMEZONE`                      | `America/Chicago`         | Generic timezone                  |
| `TZ`                                    | `America/Chicago`         | System timezone                   |
| `N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS` | `true`                    | Enforce file permissions          |
| `N8N_BLOCK_ENV_ACCESS_IN_NODE`          | `true`                    | Block environment access in nodes |
| `N8N_RUNNERS_ENABLED`                   | `true`                    | Enable n8n runners                |
| `N8N_METRICS`                           | `true`                    | Enable metrics collection         |
| `N8N_RELEASE_TYPE`                      | `stable`                  | Release type                      |
| `DB_SQLITE_POOL_SIZE`                   | `10`                      | SQLite connection pool size       |
| `IMAGE_NAME`                            | `docker.n8n.io/n8nio/n8n` | Docker image name                 |

### API Keys (Optional)

| Variable                | Description                          | Get Key From                   |
| ----------------------- | ------------------------------------ | ------------------------------ |
| `OPENWEATHER_API_KEY`   | OpenWeather API key for weather data | https://openweathermap.org/api |
| `NEWS_API_KEY`          | News API key for news aggregation    | https://newsapi.org/           |
| `SLACK_BOT_OAUTH_TOKEN` | Slack bot token for notifications    | https://api.slack.com/apps     |

### Database Configuration

| Variable            | Default    | Description              |
| ------------------- | ---------- | ------------------------ |
| `POSTGRES_DB`       | `n8n`      | PostgreSQL database name |
| `POSTGRES_USER`     | `n8n`      | PostgreSQL username      |
| `POSTGRES_PASSWORD` | `n8n`      | PostgreSQL password      |
| `REDIS_HOST`        | `redis`    | Redis hostname           |
| `REDIS_PORT`        | `6379`     | Redis port               |
| `MONGO_USERNAME`    | `admin`    | MongoDB username         |
| `MONGO_PASSWORD`    | `password` | MongoDB password         |

### n8n License (Optional)

| Variable                         | Default | Description                             |
| -------------------------------- | ------- | --------------------------------------- |
| `N8N_LICENSE_ACTIVATION_KEY`     | (empty) | n8n license key for enterprise features |
| `N8N_LICENSE_AUTO_RENEW_ENABLED` | `false` | Automatically renew license             |

### Email Configuration (SMTP)

| Variable          | Default                             | Description                 |
| ----------------- | ----------------------------------- | --------------------------- |
| `N8N_EMAIL_MODE`  | `smtp`                              | Email mode (smtp)           |
| `N8N_SMTP_HOST`   | `mailhog`                           | SMTP server hostname        |
| `N8N_SMTP_PORT`   | `1025`                              | SMTP server port            |
| `N8N_SMTP_USER`   | (empty)                             | SMTP username (if required) |
| `N8N_SMTP_PASS`   | (empty)                             | SMTP password (if required) |
| `N8N_SMTP_SENDER` | `n8n Demo <noreply@n8n-demo.local>` | Email sender address        |
| `N8N_SMTP_SSL`    | `false`                             | Use SSL/TLS for SMTP        |

The demo uses **MailHog** as a local SMTP server that catches all emails for testing.

- SMTP Server: `mailhog:1025` (no authentication required)
- Web UI: http://localhost:8025 (view all captured emails)

### Datadog Configuration

| Variable     | Default         | Description                            |
| ------------ | --------------- | -------------------------------------- |
| `DD_API_KEY` | (required)      | Your Datadog API key                   |
| `DD_SITE`    | `datadoghq.com` | Your Datadog site (e.g., datadoghq.eu) |

The Datadog Agent is configured to:

- Collect logs from all containers
- Enable APM and profiling
- Collect metrics via Autodiscovery
- Monitor n8n workflow executions via Prometheus metrics

### Monitoring

| Variable                 | Default | Description            |
| ------------------------ | ------- | ---------------------- |
| `PROMETHEUS_PORT`        | `9090`  | Prometheus port        |
| `GRAFANA_PORT`           | `3000`  | Grafana port           |
| `GRAFANA_ADMIN_PASSWORD` | `admin` | Grafana admin password |

## Customization

### Changing Timezone

Edit the `.env` file:

```bash
GENERIC_TIMEZONE=Europe/London
TZ=Europe/London
```

### Changing Port

Edit the `.env` file:

```bash
HOST_PORT=8080
```

### Using Different n8n Version

Edit the `.env` file:

```bash
IMAGE_NAME=docker.n8n.io/n8nio/n8n:latest
```

## Managing the Environment

### Stop Services

```bash
# Stop all services
docker compose down

# Stop but keep data
docker compose stop
```

### Restart Services

```bash
# Restart all services
docker compose restart

# Restart specific service
docker compose restart n8n
```

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f n8n
```

### Clean Up

```bash
# Remove all containers and volumes (deletes all data!)
docker compose down -v

# Remove only containers (keeps data)
docker compose down
```

## Data Persistence

All data is persisted in Docker volumes:

- `n8n_data` - n8n workflows and settings
- `postgres_data` - PostgreSQL databases
- `redis_data` - Redis cache
- `mongodb_data` - MongoDB documents
- `elasticsearch_data` - Elasticsearch indices
- `prometheus_data` - Prometheus metrics
- `grafana_data` - Grafana dashboards

## Integration with Datadog

This environment is designed to be monitored with Datadog. See the parent repository for:

- **[CLAUDE.md](../../CLAUDE.md)** - Guide for building an n8n Datadog integration
- **[HTTP API Example](../http-api/)** - Example integration code
- **[Best Practices](../../documentation/best-practices.md)** - Integration development guidelines

### Metrics to Monitor

- **Workflow Executions** - Success/failure rates, execution times
- **Database Performance** - Query times, connection pools, cache hit rates
- **API Response Times** - External API latencies
- **Resource Usage** - CPU, memory, disk I/O
- **Queue Depths** - Redis queue sizes
- **Service Health** - Uptime, availability

## Troubleshooting

### Port Already in Use

```bash
# Check what's using the port
lsof -i :5678

# Change port in .env
HOST_PORT=8080

# Restart
docker compose up -d
```

### Services Not Starting

```bash
# Check logs
docker compose logs -f

# Check Docker resources
docker stats

# Increase Docker memory limit if needed
# Docker Desktop → Settings → Resources → Memory
```

### Workflows Not Running

```bash
# Check workflow status
docker compose exec n8n n8n list:workflow

# Activate all workflows
docker compose exec n8n n8n update:workflow --all --active=true

# Check for errors
docker compose logs -f n8n
```

### Database Connection Issues

```bash
# Check PostgreSQL is ready
docker compose exec postgres pg_isready -U n8n

# Recreate database tables
docker compose exec -T postgres psql -U n8n -d n8n < scripts/create-database-tables.sql

# Check Redis
docker compose exec redis redis-cli ping

# Check MongoDB
docker compose exec mongodb mongosh --eval "db.adminCommand('ping')"
```

## Additional Resources

### n8n Resources

- [n8n Documentation](https://docs.n8n.io/)
- [n8n Community](https://community.n8n.io/)
- [n8n GitHub](https://github.com/n8n-io/n8n)
- [n8n API Documentation](https://docs.n8n.io/api/)

### Repository Resources

- [Main README](../../README.md) - Repository overview
- [Getting Started](../../getting-started/README.md) - Datadog integration development
- [Best Practices](../../documentation/best-practices.md) - Development guidelines
- [CLAUDE.md](../../CLAUDE.md) - AI-assisted development guide

## What's Next?

1. **Explore Workflows** - Check out the 6 demo workflows in the n8n UI
2. **Add API Keys** - Configure real API keys for live data
3. **Create Custom Workflows** - Build your own automation workflows
4. **Set Up Monitoring** - Configure Grafana dashboards
5. **Build Datadog Integration** - Monitor n8n with Datadog
6. **Contribute** - Share your workflows and improvements

---

**Need help?** See [QUICK_START.md](QUICK_START.md) for a faster setup guide or [SETUP_GUIDE.md](SETUP_GUIDE.md) for detailed instructions.
