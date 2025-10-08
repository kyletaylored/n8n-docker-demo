# Init Container Setup Guide

This guide explains the automated initialization system for the n8n demo environment.

**Quick Navigation:** [Main Demo README](README.md) | [Init Container Details](init-container/README.md) | [Docker Compose](docker-compose.yml) | [Quick Start](QUICK_START.md)

## Overview

The init container is a custom Docker container that automatically sets up your n8n demo environment with **zero manual steps**. It runs once when you start the environment and exits after completing all setup tasks.

## Why Use an Init Container?

### Problems It Solves

1. **Manual Setup Steps** - No more running scripts after `docker compose up`
2. **Timing Issues** - Handles waiting for services to be ready automatically
3. **Idempotency** - Safe to run multiple times, won't duplicate data
4. **API Key Management** - Automatically patches workflows with your API keys
5. **Consistency** - Same setup every time, no human error

### Traditional Approach vs Init Container

**Traditional (Manual):**

```bash
docker compose up -d
./setup-demo.sh              # Manual step
./create-credentials.sh      # Manual step
./import-workflows.sh        # Manual step
```

**Init Container (Automated):**

```bash
docker compose up -d         # Everything happens automatically
```

## How It Works

### Architecture

```
┌─────────────────────────────────────────┐
│  docker compose up                      │
└─────────────────┬───────────────────────┘
                  │
      ┌───────────┴───────────┐
      │                       │
      ▼                       ▼
┌──────────┐            ┌──────────┐
│ postgres │            │  redis   │
└────┬─────┘            └────┬─────┘
     │                       │
     └───────┬───────────────┘
             │
             ▼
      ┌─────────────┐
      │  n8n-init   │ ◄── Init container runs
      └──────┬──────┘
             │
             │ Performs setup:
             │ 1. Wait for n8n
             │ 2. Create owner
             │ 3. Create credentials
             │ 4. Import workflows
             │ 5. Activate workflows
             │
             ▼
      ┌─────────────┐
      │ Exits (0)   │
      └──────┬──────┘
             │
             ▼
      ┌─────────────┐
      │     n8n     │ ◄── n8n starts after init completes
      └─────────────┘
```

### Docker Compose Dependencies

The init container uses `depends_on` with health conditions:

```yaml
services:
  n8n:
    depends_on:
      n8n-init:
        condition: service_completed_successfully

  n8n-init:
    depends_on:
      - postgres
      - redis
    restart: "no" # Only runs once
```

This ensures:

1. Init waits for postgres and redis
2. Init completes its work
3. n8n only starts after init succeeds
4. Init never restarts

## Configuration

### Required Environment Variables

Set these in your `.env` file:

```bash
# n8n API Key (required for init container)
N8N_API_KEY=your-secure-random-api-key-here

# Owner User (required)
N8N_OWNER_EMAIL=admin@example.com
N8N_OWNER_PASSWORD=your-secure-password
N8N_OWNER_FIRST_NAME=Admin
N8N_OWNER_LAST_NAME=User
```

### Optional API Keys

```bash
# External services (optional, workflows work without these)
OPENWEATHER_API_KEY=your_openweather_api_key
NEWS_API_KEY=your_news_api_key
SLACK_OAUTH_TOKEN=xoxb-your-slack-token
```

## What the Init Container Does

### Step 1: Wait for Services

**Script:** `wait-for-n8n.sh`, `wait-for-postgres.sh`

- Polls n8n health endpoint (`/healthz`)
- Verifies PostgreSQL connection with `psql`
- Retries with exponential backoff
- Fails gracefully if services don't start

### Step 2: Create Owner User

**Script:** `setup-owner.sh`

- Calls `POST /api/v1/owner` endpoint
- Creates the initial n8n owner user
- **Idempotent:** Skips if owner already exists

```bash
# Creates user with credentials from env vars
Email: ${N8N_OWNER_EMAIL}
Password: ${N8N_OWNER_PASSWORD}
```

### Step 3: Create Credentials

**Script:** `create-credentials.sh`

Creates credentials for:

- OpenWeather API (HTTP Header Auth)
- News API (HTTP Header Auth)
- Slack (OAuth2)
- PostgreSQL (Database)
- Redis (Cache)
- MongoDB (Database)

**Idempotent:** Checks if credential name exists before creating

### Step 4: Import Workflows

**Script:** `import-workflows.sh`

- Reads all `.json` files from `/workflows`
- **Patches workflows with API keys:**
  - Detects OpenWeather workflows
  - Adds `appid` query parameter with `$OPENWEATHER_API_KEY`
  - Creates temporary patched copy
  - Imports patched workflow
- **Idempotent:** Skips workflows that already exist

### Step 5: Activate Workflows

**Script:** `activate-workflows.sh`

- Gets all workflows via API
- Activates each workflow with `PATCH /api/v1/workflows/{id}`
- **Idempotent:** Skips workflows already active

## OpenWeather API Key Patching

The init container automatically injects your OpenWeather API key into the weather monitoring workflow:

### Before Patching (Workflow JSON)

```json
{
  "name": "Get Weather",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "url": "https://api.openweathermap.org/data/2.5/weather?q=London"
  }
}
```

### After Patching (Automatically Applied)

```json
{
  "name": "Get Weather",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "url": "https://api.openweathermap.org/data/2.5/weather?q=London",
    "queryParameters": {
      "parameters": [
        {
          "name": "appid",
          "value": "your_actual_api_key_here"
        }
      ]
    }
  }
}
```

This happens **automatically** when you set `OPENWEATHER_API_KEY` in your `.env` file.

## Monitoring Init Container

### Watch Real-Time Progress

```bash
# Follow init container logs
docker compose logs -f n8n-init
```

### Check Init Status

```bash
# Check if init completed successfully
docker compose ps n8n-init

# Should show: Exit 0
```

### View Complete Logs

```bash
# View all init logs
docker compose logs n8n-init

# Example output:
# ==================================================
# n8n Demo Environment Initialization
# ==================================================
#
# Waiting for n8n to be ready...
# n8n is ready!
# Waiting for PostgreSQL to be ready...
# PostgreSQL is ready!
# Setting up n8n owner user...
# Owner created successfully
# Creating credentials from environment variables...
#   Creating credential: OpenWeather API
#     Created successfully
# Importing workflows...
#   Importing workflow: Weather Monitor
#     Patching OpenWeather API key into workflow
#     Imported successfully
# Activating workflows...
#   Weather Monitor: activating...
#     Activated successfully
#
# ==================================================
# Initialization Complete!
# ==================================================
```

## Troubleshooting

### Init Container Fails

**Check logs:**

```bash
docker compose logs n8n-init
```

**Common issues:**

1. **N8N_API_KEY not set**

   ```
   Error: N8N_API_KEY not set, cannot import workflows
   ```

   **Fix:** Add `N8N_API_KEY` to `.env` file

2. **n8n not starting**

   ```
   ERROR: n8n did not become ready in time
   ```

   **Fix:** Check n8n logs: `docker compose logs n8n`

3. **PostgreSQL not ready**
   ```
   ERROR: PostgreSQL did not become ready in time
   ```
   **Fix:** Check PostgreSQL logs: `docker compose logs postgres`

### Rebuild Init Container

If you modify init scripts:

```bash
# Rebuild the init container
docker compose build n8n-init

# Restart everything
docker compose down
docker compose up -d
```

### Reset Everything

Start from scratch:

```bash
# Stop and remove everything
docker compose down -v

# Remove all data
rm -rf n8n_data postgres_data mongodb_data

# Start fresh
docker compose up -d
```

### Manual Init Override

Run init manually for debugging:

```bash
# Start services without init
docker compose up -d postgres redis n8n

# Run init manually
docker compose run --rm n8n-init

# Or run specific script
docker compose run --rm n8n-init /scripts/import-workflows.sh
```

## Security Best Practices

1. **Strong API Key:** Generate with `openssl rand -hex 32`
2. **Secure Passwords:** Don't use default `admin` in production
3. **Environment Files:** Never commit `.env` to git
4. **Init Logs:** May contain sensitive data, clear after setup
5. **No Persistence:** Init container stores nothing, data goes to n8n

## Development

### Adding New Credentials

1. Edit `init-container/scripts/create-credentials.sh`
2. Add environment variable to `docker-compose.yml`
3. Document in `env.example`
4. Rebuild: `docker compose build n8n-init`

### Adding Workflow Patching

1. Edit `init-container/scripts/import-workflows.sh`
2. Add patching logic to `patch_*_workflow()` function
3. Test with `docker compose run --rm n8n-init`

### Testing Init Scripts Locally

```bash
cd init-container/scripts

# Test wait script
N8N_HOST=localhost N8N_PORT=5678 ./wait-for-n8n.sh

# Test import with debug
set -x
./import-workflows.sh
```

## Advanced Configuration

### Custom Retry Limits

Edit `init-container/scripts/wait-for-n8n.sh`:

```bash
MAX_RETRIES=120  # Wait longer
RETRY_INTERVAL=5 # Check less frequently
```

### Skip Certain Steps

Modify `init-container/scripts/init.sh` to comment out steps:

```bash
# /scripts/create-credentials.sh  # Skip credentials
```

### Custom Workflow Directory

Mount different workflow directory in `docker-compose.yml`:

```yaml
volumes:
  - ./my-custom-workflows:/workflows:ro
```

## Related Documentation

- [Init Container Implementation](init-container/README.md) - Technical details
- [Main Demo README](README.md) - Complete demo documentation
- [Quick Start](QUICK_START.md) - Fast setup guide
- [Credentials Guide](CREDENTIALS_GUIDE.md) - Credential management
- [Docker Compose](docker-compose.yml) - Service configuration

---

**Last Updated:** This guide is maintained alongside the init container implementation.
