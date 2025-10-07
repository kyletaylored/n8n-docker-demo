# Credentials from Environment Variables - Solution Overview

This document explains how credentials are automatically created from environment variables in the n8n demo setup.

**Quick Navigation:** [Main Demo README](README.md) | [User Guide](CREDENTIALS_GUIDE.md) | [Security](../../SECURITY.md) | [Setup Script](setup-demo.sh) | [Back to Repository](../../README.md)

## Problem Statement

How can we use credentials stored in our `.env` file to create the credentials that need to be stored in n8n? For example, creating an `OPENWEATHER_API_KEY` credential to use as a query credential when calling the OpenWeather API.

## Solution Architecture

### 1. Environment Variables (`.env` file)

Store API keys and configuration in a `.env` file:

```bash
# API Keys
OPENWEATHER_API_KEY=abc123xyz
NEWS_API_KEY=def456uvw
SLACK_BOT_OAUTH_TOKEN=xoxb-123-456-789

# Database credentials
POSTGRES_DB=n8n
POSTGRES_USER=n8n
POSTGRES_PASSWORD=n8n
```

### 2. Credential Creation Script

The `scripts/create-credentials-from-env.sh` script:

1. **Reads** environment variables from `.env` file
2. **Maps** environment variables to n8n credential types
3. **Creates** credentials via n8n API or CLI
4. **Validates** successful creation
5. **Reports** results

### 3. Integration with Setup

The main `setup-demo.sh` script automatically runs credential creation:

```bash
# Create credentials from environment variables
echo "🔑 Creating credentials from environment variables..."
if [ -f scripts/create-credentials-from-env.sh ]; then
    ./scripts/create-credentials-from-env.sh
fi
```

## How It Works

### Step-by-Step Process

#### 1. Load Environment Variables

```bash
# Load from .env file
set -a
source ".env"
set +a
```

#### 2. Create Credential JSON

For each API key, create the appropriate credential structure:

**OpenWeather API (HTTP Header Auth)**

```bash
DATA=$(cat <<EOF
{
  "name": "Authorization",
  "value": "$OPENWEATHER_API_KEY"
}
EOF
)
```

**Slack Bot (OAuth2)**

```bash
DATA=$(cat <<EOF
{
  "accessToken": "$SLACK_BOT_OAUTH_TOKEN"
}
EOF
)
```

**PostgreSQL (Database)**

```bash
DATA=$(cat <<EOF
{
  "host": "postgres",
  "port": 5432,
  "database": "$POSTGRES_DB",
  "user": "$POSTGRES_USER",
  "password": "$POSTGRES_PASSWORD",
  "ssl": "disable"
}
EOF
)
```

#### 3. Create via API (Primary Method)

```bash
curl -X POST http://localhost:5678/api/v1/credentials \
  -H "Content-Type: application/json" \
  -d '{
    "name": "OpenWeather API",
    "type": "httpHeaderAuth",
    "data": {
      "name": "Authorization",
      "value": "abc123xyz"
    }
  }'
```

#### 4. Fallback to CLI (If API Fails)

```bash
# Create credential file
cat > /tmp/credential.json <<EOF
{
  "name": "OpenWeather API",
  "type": "httpHeaderAuth",
  "data": {
    "name": "Authorization",
    "value": "abc123xyz"
  }
}
EOF

# Import via CLI
docker compose exec n8n n8n import:credentials --input=/tmp/credential.json
```

## Credential Type Mapping

### Environment Variable → n8n Credential Type

| Environment Variable    | n8n Credential Type | Usage               |
| ----------------------- | ------------------- | ------------------- |
| `OPENWEATHER_API_KEY`   | `httpHeaderAuth`    | Weather API calls   |
| `NEWS_API_KEY`          | `httpHeaderAuth`    | News API calls      |
| `SLACK_BOT_OAUTH_TOKEN` | `slackOAuth2Api`    | Slack notifications |
| `POSTGRES_*`            | `postgres`          | PostgreSQL database |
| `REDIS_*`               | `redis`             | Redis cache         |
| `MONGO_*`               | `mongoDb`           | MongoDB database    |

### Credential Structure Examples

#### HTTP Header Authentication

Used for: OpenWeather API, News API

```json
{
  "name": "OpenWeather API",
  "type": "httpHeaderAuth",
  "data": {
    "name": "Authorization",
    "value": "YOUR_API_KEY"
  }
}
```

**How it works:**

- Adds HTTP header: `Authorization: YOUR_API_KEY`
- Used in HTTP Request nodes
- Can customize header name (e.g., `X-Api-Key`)

#### OAuth2 Authentication

Used for: Slack Bot

```json
{
  "name": "Slack Bot",
  "type": "slackOAuth2Api",
  "data": {
    "accessToken": "xoxb-YOUR-TOKEN"
  }
}
```

**How it works:**

- Uses OAuth2 bearer token
- Automatically adds to Authorization header
- Supports token refresh (if configured)

#### Database Credentials

Used for: PostgreSQL, Redis, MongoDB

**PostgreSQL:**

```json
{
  "name": "PostgreSQL Demo",
  "type": "postgres",
  "data": {
    "host": "postgres",
    "port": 5432,
    "database": "n8n",
    "user": "n8n",
    "password": "n8n",
    "ssl": "disable"
  }
}
```

**Redis:**

```json
{
  "name": "Redis Demo",
  "type": "redis",
  "data": {
    "host": "redis",
    "port": 6379,
    "database": 0
  }
}
```

**MongoDB:**

```json
{
  "name": "MongoDB Demo",
  "type": "mongoDb",
  "data": {
    "connectionString": "mongodb://admin:password@mongodb:27017/demo?authSource=admin"
  }
}
```

## Usage in Workflows

### Referencing Credentials

Workflows reference credentials by name and type:

```json
{
  "nodes": [
    {
      "name": "Get Weather",
      "type": "n8n-nodes-base.httpRequest",
      "parameters": {
        "url": "https://api.openweathermap.org/data/2.5/weather",
        "authentication": "genericCredentialType",
        "genericAuthType": "httpHeaderAuth"
      },
      "credentials": {
        "httpHeaderAuth": {
          "name": "OpenWeather API"
        }
      }
    }
  ]
}
```

### Example: Weather Monitor Workflow

```json
{
  "nodes": [
    {
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "minutes",
              "minutesInterval": 5
            }
          ]
        }
      },
      "name": "Every 5 minutes",
      "type": "n8n-nodes-base.scheduleTrigger"
    },
    {
      "parameters": {
        "url": "https://api.openweathermap.org/data/2.5/weather",
        "authentication": "genericCredentialType",
        "genericAuthType": "httpHeaderAuth",
        "options": {
          "qs": {
            "q": "London",
            "units": "metric"
          }
        }
      },
      "credentials": {
        "httpHeaderAuth": {
          "name": "OpenWeather API"
        }
      },
      "name": "Get Weather Data",
      "type": "n8n-nodes-base.httpRequest"
    },
    {
      "parameters": {
        "operation": "insert",
        "table": "weather_data",
        "columns": "city,temperature,humidity,pressure,wind_speed"
      },
      "credentials": {
        "postgres": {
          "name": "PostgreSQL Demo"
        }
      },
      "name": "Save to Database",
      "type": "n8n-nodes-base.postgres"
    }
  ]
}
```

## Automation Flow

### Complete Setup Process

```
1. User runs: ./setup-demo.sh
   ↓
2. Script creates .env from template
   ↓
3. Docker Compose starts all services
   ↓
4. Wait for n8n to be ready
   ↓
5. Run: ./scripts/create-credentials-from-env.sh
   ↓
6. For each API key in .env:
   a. Check if key is configured
   b. Create credential JSON
   c. Try API creation
   d. Fallback to CLI if needed
   e. Validate success
   ↓
7. Import workflows
   ↓
8. Activate workflows
   ↓
9. Workflows use credentials automatically
```

## Security Considerations

### Best Practices

1. **Never commit `.env` file**

   ```bash
   # Add to .gitignore
   .env
   ```

2. **Use `.env.example` as template**

   ```bash
   cp env.example .env
   # Then edit .env with real values
   ```

3. **Rotate API keys regularly**

   ```bash
   # Update .env with new keys
   # Re-run credential creation
   ./scripts/create-credentials-from-env.sh
   ```

4. **Limit API key permissions**

   - Use read-only keys when possible
   - Restrict by IP/domain
   - Set rate limits

5. **Use separate keys per environment**

   ```bash
   # Development
   OPENWEATHER_API_KEY=dev_key_here

   # Production
   OPENWEATHER_API_KEY=prod_key_here
   ```

### n8n Credential Security

n8n automatically:

- Encrypts credentials at rest
- Masks sensitive data in UI
- Restricts API access
- Logs credential usage

## Troubleshooting

### Credential Creation Fails

**Problem:** Script reports "Credential creation failed"

**Solution:**

```bash
# 1. Check n8n is running
curl http://localhost:5678

# 2. Check n8n logs
docker compose logs n8n

# 3. Verify .env file
cat .env | grep API_KEY

# 4. Try manual creation
docker compose exec n8n n8n import:credentials --input=/path/to/credential.json
```

### API Key Not Working

**Problem:** Workflow fails with authentication error

**Solution:**

```bash
# 1. Verify key in .env
echo $OPENWEATHER_API_KEY

# 2. Test API key directly
curl "https://api.openweathermap.org/data/2.5/weather?q=London&appid=$OPENWEATHER_API_KEY"

# 3. Re-create credential
./scripts/create-credentials-from-env.sh

# 4. Check credential in n8n UI
# Go to Settings → Credentials → OpenWeather API
```

### Credential Not Found

**Problem:** Workflow can't find credential

**Solution:**

```bash
# 1. List all credentials
docker compose exec n8n n8n list:credentials

# 2. Check credential name matches exactly
# In workflow: "OpenWeather API"
# In n8n: "OpenWeather API" (must match)

# 3. Re-import workflow
docker compose exec n8n n8n import:workflow --input=/path/to/workflow.json
```

## Advanced Usage

### Custom Credential Types

Add support for new credential types:

```bash
# In create-credentials-from-env.sh

# Example: GitHub API
if [ -n "$GITHUB_TOKEN" ]; then
    echo "🐙 Processing GitHub API credential..."

    DATA=$(cat <<EOF
{
  "accessToken": "$GITHUB_TOKEN"
}
EOF
)

    create_credential "GitHub API" "githubOAuth2Api" "$DATA"
fi
```

### Environment-Specific Configuration

```bash
# .env.dev
OPENWEATHER_API_KEY=dev_key
API_RATE_LIMIT=60

# .env.prod
OPENWEATHER_API_KEY=prod_key
API_RATE_LIMIT=1000

# Switch environments
cp .env.prod .env
./scripts/create-credentials-from-env.sh
```

### Credential Backup and Restore

```bash
# Backup all credentials
docker compose exec n8n n8n export:credentials \
  --all \
  --output=/tmp/credentials-backup.json

docker cp n8n:/tmp/credentials-backup.json ./backups/

# Restore credentials
docker cp ./backups/credentials-backup.json n8n:/tmp/
docker compose exec n8n n8n import:credentials \
  --input=/tmp/credentials-backup.json
```

## Summary

### What We Built

1. **Automated credential creation** from environment variables
2. **Support for multiple credential types** (HTTP Auth, OAuth2, Database)
3. **Dual creation methods** (API + CLI fallback)
4. **Integration with setup script** (fully automated)
5. **Comprehensive documentation** (guides and examples)
6. **Security best practices** (encryption, rotation, separation)

### Key Benefits

- **Fast setup** - One command to create all credentials
- **Secure** - No hardcoded secrets in code
- **Repeatable** - Easy to update and rotate keys
- **Documented** - Clear mapping and examples
- ️ **Flexible** - Easy to add new credential types

### Files Created

1. `scripts/create-credentials-from-env.sh` - Main credential creation script
2. `CREDENTIALS_GUIDE.md` - Comprehensive credential management guide
3. `CREDENTIALS_SOLUTION.md` - This solution overview
4. `QUICK_START.md` - Quick start guide with credential setup
5. Updated `setup-demo.sh` - Integrated credential creation
6. Updated `README.md` - Added credential management section

This solution provides a complete, automated, and secure way to manage credentials in n8n using environment variables!
