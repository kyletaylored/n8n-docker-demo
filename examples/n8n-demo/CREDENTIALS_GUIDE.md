# n8n Credentials Management Guide

This guide explains how to manage credentials in n8n using environment variables and automated credential creation.

**Quick Navigation:** [Main Demo README](README.md) | [Quick Start](QUICK_START.md) | [Technical Solution](CREDENTIALS_SOLUTION.md) | [Security Best Practices](../../SECURITY.md) | [Back to Repository](../../README.md)

## Overview

The demo environment supports two methods for managing credentials:

1. **Automated Creation** - Create credentials from `.env` file using the provided script
2. **Manual Configuration** - Create credentials through the n8n UI

## Environment Variables

### API Keys Configuration

Edit your `.env` file to include your API keys:

```bash
# API Keys (Optional - workflows will work with demo keys)
OPENWEATHER_API_KEY=your_actual_api_key_here
NEWS_API_KEY=your_actual_news_api_key_here
SLACK_BOT_OAUTH_TOKEN=xoxb-your-actual-slack-token-here

# Database Credentials (automatically configured)
POSTGRES_DB=n8n
POSTGRES_USER=n8n
POSTGRES_PASSWORD=n8n

# Redis Configuration
REDIS_HOST=redis
REDIS_PORT=6379

# MongoDB Configuration
MONGO_USERNAME=admin
MONGO_PASSWORD=password
```

## Automated Credential Creation

### Using the Script

Run the credential creation script after starting n8n:

```bash
# Start n8n and all services
docker compose up -d

# Wait for n8n to be ready
sleep 30

# Create credentials from .env file
./scripts/create-credentials-from-env.sh
```

### What the Script Does

1. **Reads** API keys and configuration from `.env` file
2. **Creates** n8n credentials via API or CLI
3. **Validates** that credentials were created successfully
4. **Reports** success/failure for each credential

### Supported Credential Types

| Service         | Credential Type  | Environment Variable    | Required        |
| --------------- | ---------------- | ----------------------- | --------------- |
| OpenWeather API | `httpHeaderAuth` | `OPENWEATHER_API_KEY`   | Optional        |
| News API        | `httpHeaderAuth` | `NEWS_API_KEY`          | Optional        |
| Slack Bot       | `slackOAuth2Api` | `SLACK_BOT_OAUTH_TOKEN` | Optional        |
| PostgreSQL      | `postgres`       | `POSTGRES_*`            | Auto-configured |
| Redis           | `redis`          | `REDIS_*`               | Auto-configured |
| MongoDB         | `mongoDb`        | `MONGO_*`               | Auto-configured |

## Getting API Keys

### OpenWeather API

1. Go to https://openweathermap.org/api
2. Sign up for a free account
3. Navigate to API keys section
4. Copy your API key
5. Add to `.env`: `OPENWEATHER_API_KEY=your_key_here`

**Free Tier:** 60 calls/minute, 1,000,000 calls/month

### News API

1. Go to https://newsapi.org/
2. Sign up for a free account
3. Copy your API key from the dashboard
4. Add to `.env`: `NEWS_API_KEY=your_key_here`

**Free Tier:** 100 requests/day

### Slack Bot OAuth Token

1. Go to https://api.slack.com/apps
2. Create a new app or select existing
3. Navigate to "OAuth & Permissions"
4. Add required scopes:
   - `chat:write` - Send messages
   - `channels:read` - Read channel information
   - `channels:write` - Create and manage channels
5. Install app to workspace
6. Copy the "Bot User OAuth Token" (starts with `xoxb-`)
7. Add to `.env`: `SLACK_BOT_OAUTH_TOKEN=xoxb-your-token`

**Required Scopes:**

```
chat:write
channels:read
channels:write
```

## Credential Structure

### HTTP Header Authentication (OpenWeather, News API)

```json
{
  "name": "API Name",
  "type": "httpHeaderAuth",
  "data": {
    "name": "Authorization",
    "value": "YOUR_API_KEY"
  }
}
```

### Slack OAuth2

```json
{
  "name": "Slack Bot",
  "type": "slackOAuth2Api",
  "data": {
    "accessToken": "xoxb-YOUR-TOKEN"
  }
}
```

### PostgreSQL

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

## Manual Credential Creation

If you prefer to create credentials manually through the n8n UI:

### Via n8n Web Interface

1. Access n8n at http://localhost:5678
2. Go to **Settings** → **Credentials**
3. Click **Add Credential**
4. Select credential type
5. Fill in the required fields
6. Click **Save**

### Via n8n CLI

```bash
# Create a credential JSON file
cat > /tmp/my-credential.json <<EOF
{
  "name": "My API Credential",
  "type": "httpHeaderAuth",
  "data": {
    "name": "Authorization",
    "value": "my-api-key"
  }
}
EOF

# Import via CLI
docker compose exec n8n n8n import:credentials --input=/tmp/my-credential.json
```

## Updating Credentials

### Update via Script

1. Edit your `.env` file with new values
2. Re-run the credential creation script:
   ```bash
   ./scripts/create-credentials-from-env.sh
   ```

### Update via n8n UI

1. Go to **Settings** → **Credentials**
2. Find the credential to update
3. Click **Edit**
4. Update the values
5. Click **Save**

## Using Credentials in Workflows

### Referencing Credentials

In workflow nodes, credentials are referenced by name:

```json
{
  "credentials": {
    "httpHeaderAuth": {
      "id": "credential-id",
      "name": "OpenWeather API"
    }
  }
}
```

### Example: OpenWeather API Node

```json
{
  "parameters": {
    "url": "https://api.openweathermap.org/data/2.5/weather",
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
  }
}
```

## Security Best Practices

### Environment Variables

1. **Never commit** `.env` file to version control
2. **Use** `.env.example` as a template
3. **Rotate** API keys regularly
4. **Limit** API key permissions to minimum required

### n8n Credentials

1. **Encrypt** credentials at rest (n8n does this automatically)
2. **Use** separate credentials for dev/staging/prod
3. **Audit** credential access regularly
4. **Delete** unused credentials

### API Key Management

1. **Monitor** API usage and rate limits
2. **Set up** alerts for unusual activity
3. **Use** API key restrictions (IP, domain, etc.)
4. **Document** which keys are used where

## Troubleshooting

### Credential Creation Fails

**Problem:** Script reports credential creation failed

**Solutions:**

1. Check n8n is running: `curl http://localhost:5678`
2. Check n8n logs: `docker compose logs n8n`
3. Verify `.env` file exists and has correct values
4. Try manual creation via n8n UI

### API Key Not Working

**Problem:** Workflow fails with authentication error

**Solutions:**

1. Verify API key is correct in `.env`
2. Check API key hasn't expired
3. Verify API key has required permissions
4. Check rate limits haven't been exceeded
5. Re-run credential creation script

### Credential Not Found in Workflow

**Problem:** Workflow can't find credential

**Solutions:**

1. Check credential name matches exactly
2. Verify credential was created successfully
3. Check credential type matches node requirements
4. Restart n8n: `docker compose restart n8n`

## Integration with Setup Script

### Automatic Credential Creation

Add to `setup-demo.sh` after workflow import:

```bash
# Create credentials from environment variables
echo "🔑 Creating credentials from environment variables..."
if [ -f scripts/create-credentials-from-env.sh ]; then
    ./scripts/create-credentials-from-env.sh
else
    echo "⚠️  Credential creation script not found"
    echo "   You can create credentials manually or run:"
    echo "   ./scripts/create-credentials-from-env.sh"
fi
```

## Example Workflow

Here's how the Weather Monitor workflow uses the OpenWeather API credential:

```json
{
  "nodes": [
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
    }
  ]
}
```

## Advanced Usage

### Environment-Specific Credentials

Use different `.env` files for different environments:

```bash
# Development
cp .env.dev .env
./scripts/create-credentials-from-env.sh

# Production
cp .env.prod .env
./scripts/create-credentials-from-env.sh
```

### Credential Templates

Create reusable credential templates:

```bash
# Template for HTTP Header Auth
cat > templates/http-header-auth.json <<EOF
{
  "name": "{{NAME}}",
  "type": "httpHeaderAuth",
  "data": {
    "name": "{{HEADER_NAME}}",
    "value": "{{API_KEY}}"
  }
}
EOF
```

### Bulk Credential Management

Export all credentials for backup:

```bash
docker compose exec n8n n8n export:credentials --output=/tmp/credentials-backup.json
docker cp n8n:/tmp/credentials-backup.json ./backups/
```

Import credentials from backup:

```bash
docker cp ./backups/credentials-backup.json n8n:/tmp/
docker compose exec n8n n8n import:credentials --input=/tmp/credentials-backup.json
```

This guide provides everything needed to manage credentials effectively in your n8n demo environment!
