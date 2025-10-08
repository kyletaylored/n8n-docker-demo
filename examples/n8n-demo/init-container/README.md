# n8n Init Container

An automated initialization container that sets up the n8n demo environment with zero manual intervention.

**Quick Navigation:** [Main Demo README](../README.md) | [Docker Compose](../docker-compose.yml) | [Scripts](#scripts) | [Back to Repository](../../../README.md)

## Purpose

This init container automatically:

1. Waits for n8n and PostgreSQL to be ready
2. Creates the n8n owner user
3. Creates credentials from environment variables
4. Imports all demo workflows
5. Patches workflows with API keys (e.g., OpenWeather)
6. Activates all workflows

## How It Works

The init container runs as a one-time setup service in Docker Compose using `depends_on` with `condition: service_completed_successfully`. This ensures n8n only starts after initialization is complete.

### Startup Sequence

```
1. docker compose up
2. postgres + redis start
3. n8n starts (but waits)
4. n8n-init starts
5. n8n-init waits for services
6. n8n-init performs setup
7. n8n-init exits successfully
8. n8n becomes available
```

## Configuration

All configuration is done through environment variables in your `.env` file:

### Required Variables

```bash
# n8n API Key (generate a secure random string)
N8N_API_KEY=your-secure-api-key-here

# Owner User Credentials
N8N_OWNER_EMAIL=admin@example.com
N8N_OWNER_PASSWORD=admin
```

### Optional API Keys

```bash
# External API Keys (workflows will be patched with these)
OPENWEATHER_API_KEY=your_openweather_key
NEWS_API_KEY=your_news_api_key
SLACK_OAUTH_TOKEN=your_slack_token
```

## Scripts

### Main Scripts

| Script                  | Purpose                           |
| ----------------------- | --------------------------------- |
| `init.sh`               | Main orchestration script         |
| `wait-for-n8n.sh`       | Waits for n8n health check        |
| `wait-for-postgres.sh`  | Waits for PostgreSQL              |
| `setup-owner.sh`        | Creates n8n owner user            |
| `create-credentials.sh` | Creates credentials from env vars |
| `import-workflows.sh`   | Imports and patches workflows     |
| `activate-workflows.sh` | Activates all workflows           |

### Script Details

#### init.sh

Main orchestration script that runs all setup steps in order. Exits with status 0 on success.

#### wait-for-n8n.sh

Polls the n8n health endpoint (`/healthz`) until it responds. Configurable retries and intervals:

```bash
MAX_RETRIES=60
RETRY_INTERVAL=2
```

#### wait-for-postgres.sh

Uses `psql` to verify PostgreSQL connection. Ensures database is ready before setup.

#### setup-owner.sh

Creates the n8n owner user via the `/api/v1/owner` endpoint. Checks if owner exists first to make the operation idempotent.

**Idempotent:** Can run multiple times safely - skips if owner already exists.

#### create-credentials.sh

Creates credentials for:

- OpenWeather API (HTTP Header Auth)
- News API (HTTP Header Auth)
- Slack (OAuth2)
- PostgreSQL (Database Connection)
- Redis (Cache Connection)
- MongoDB (Database Connection)

**Idempotent:** Checks if credential exists before creating.

#### import-workflows.sh

Imports all workflows from `/workflows` directory. Special handling:

1. **OpenWeather Workflow Patching:** Automatically adds the `OPENWEATHER_API_KEY` as a query parameter (`appid`) to OpenWeather API requests
2. **Duplicate Detection:** Checks if workflow name already exists
3. **Temporary File Handling:** Creates temporary copies for patching

**Idempotent:** Skips workflows that already exist.

#### activate-workflows.sh

Activates all imported workflows via the PATCH `/api/v1/workflows/{id}` endpoint.

**Idempotent:** Skips workflows already active.

## Workflow Patching

The init container automatically patches workflows with API keys:

### OpenWeather API Key Injection

For the weather monitoring workflow, the container:

1. Detects HTTP Request nodes with `openweathermap` in the URL
2. Adds query parameters:
   ```json
   {
     "queryParameters": {
       "parameters": [
         {
           "name": "appid",
           "value": "${OPENWEATHER_API_KEY}"
         }
       ]
     }
   }
   ```
3. Imports the patched workflow

This allows workflows to use API keys from environment variables without manual configuration.

## Troubleshooting

### Init Container Fails

Check logs:

```bash
docker compose logs n8n-init
```

Common issues:

1. **n8n not responding:** Increase `MAX_RETRIES` in `wait-for-n8n.sh`
2. **API key missing:** Set `N8N_API_KEY` in `.env`
3. **PostgreSQL not ready:** Check PostgreSQL logs

### Credentials Not Created

Ensure environment variables are set:

```bash
docker compose config | grep -E "(API_KEY|TOKEN)"
```

If missing, add to `.env` file.

### Workflows Not Imported

Check workflow directory:

```bash
ls -la workflows/
```

Verify workflows are valid JSON:

```bash
jq . workflows/01-weather-monitor.json
```

### Workflows Not Active

Check activation logs in init container. If workflows exist but aren't active, manually activate:

```bash
docker compose exec n8n n8n update:workflow --all --active=true
```

## Development

### Testing the Init Container

Build and test the init container:

```bash
# Build the image
docker compose build n8n-init

# Run init container standalone (for testing)
docker compose run --rm n8n-init

# View logs
docker compose logs -f n8n-init
```

### Adding New Credentials

1. Edit `create-credentials.sh`
2. Add environment variable to `docker-compose.yml` under `n8n-init.environment`
3. Document in `.env.example`

Example:

```bash
# In create-credentials.sh
if [ -n "$MY_API_KEY" ]; then
    create_credential \
        "My Service" \
        "httpHeaderAuth" \
        "{\"name\": \"X-API-Key\", \"value\": \"${MY_API_KEY}\"}"
fi
```

### Adding Workflow Patching

To patch additional workflows, edit `import-workflows.sh`:

```bash
patch_my_workflow() {
    local workflow_file="$1"

    if [[ "$workflow_file" == *"myworkflow"* ]]; then
        jq --arg key "$MY_API_KEY" '
            .nodes |= map(
                if .type == "n8n-nodes-base.httpRequest" then
                    .parameters.headerParameters = {
                        "parameters": [{"name": "X-API-Key", "value": $key}]
                    }
                else . end
            )
        ' "$workflow_file" > "$workflow_file.tmp"
        mv "$workflow_file.tmp" "$workflow_file"
    fi
}
```

## Security Considerations

1. **API Keys in Environment:** Never commit `.env` files with real API keys
2. **Init Container Logs:** May contain sensitive data - clear after setup
3. **Temporary Files:** Cleaned up automatically after workflow patching
4. **No Persistence:** Init container doesn't store credentials - they're created in n8n

## Rebuild After Changes

If you modify init container scripts:

```bash
# Rebuild the init container
docker compose build n8n-init

# Restart with new init container
docker compose down
docker compose up -d
```

## Manual Override

To skip the init container and run setup manually:

```bash
# Start without init
docker compose up -d postgres redis n8n

# Run setup scripts manually
docker compose run --rm n8n-init
```

## Files

```
init-container/
├── Dockerfile                      # Container definition
├── README.md                       # This file
└── scripts/
    ├── init.sh                     # Main orchestrator
    ├── wait-for-n8n.sh            # Health check waiter
    ├── wait-for-postgres.sh       # Database waiter
    ├── setup-owner.sh             # User creation
    ├── create-credentials.sh      # Credential setup
    ├── import-workflows.sh        # Workflow import + patching
    └── activate-workflows.sh      # Workflow activation
```

## Related Documentation

- [Main Demo README](../README.md) - Complete demo documentation
- [Quick Start](../QUICK_START.md) - Fast setup guide
- [Credentials Guide](../CREDENTIALS_GUIDE.md) - Credential management
- [Docker Compose](../docker-compose.yml) - Service configuration
- [Security Best Practices](../../../SECURITY.md) - Security guidelines

---

**Last Updated:** This documentation is maintained alongside the init container implementation.
