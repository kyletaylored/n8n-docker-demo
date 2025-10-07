# n8n API Reference for Demo Setup

This document provides the correct API endpoints and CLI commands for setting up the n8n demo environment.

## Available n8n CLI Commands

Based on the n8n CLI help output, these are the available commands:

### Import/Export Commands

```bash
# Import workflows
n8n import:workflow --input=file.json
n8n import:workflow --separate --input=directory/

# Import credentials
n8n import:credentials --input=file.json

# Export workflows
n8n export:workflow --output=file.json
n8n export:workflow --separate --output=directory/

# Export credentials
n8n export:credentials --output=file.json

# List workflows
n8n list:workflow

# Update workflows (activate/deactivate)
n8n update:workflow --all --active=true   # Activate all workflows
n8n update:workflow --all --active=false  # Deactivate all workflows
n8n update:workflow --id=5 --active=true  # Activate specific workflow
```

### Execution Commands

```bash
# Execute single workflow
n8n execute --id=WORKFLOW_ID

# Execute multiple workflows
n8n execute-batch --ids=ID1,ID2,ID3
```

### Management Commands

```bash
# Start n8n
n8n start

# Start webhook process
n8n webhook

# Start worker
n8n worker

# Generate audit report
n8n audit
```

## REST API Endpoints

For operations not available via CLI, use the REST API:

### User Management

```bash
# Create users (POST /api/v1/users)
curl -X POST http://localhost:5678/api/v1/users \
  -H "Content-Type: application/json" \
  -H "X-N8N-API-KEY: YOUR_API_KEY" \
  -d '[{
    "email": "demo@example.com",
    "role": "global:member"
  }]'

# List users (GET /api/v1/users)
curl http://localhost:5678/api/v1/users \
  -H "X-N8N-API-KEY: YOUR_API_KEY"

# Get user by ID (GET /api/v1/users/{id})
curl http://localhost:5678/api/v1/users/USER_ID \
  -H "X-N8N-API-KEY: YOUR_API_KEY"
```

### Project Management

```bash
# Create project (POST /api/v1/projects)
curl -X POST http://localhost:5678/api/v1/projects \
  -H "Content-Type: application/json" \
  -H "X-N8N-API-KEY: YOUR_API_KEY" \
  -d '{
    "name": "Demo Workflows"
  }'

# List projects (GET /api/v1/projects)
curl http://localhost:5678/api/v1/projects \
  -H "X-N8N-API-KEY: YOUR_API_KEY"
```

### Workflow Management

```bash
# List workflows (GET /api/v1/workflows)
curl http://localhost:5678/api/v1/workflows \
  -H "X-N8N-API-KEY: YOUR_API_KEY"

# Activate workflow (POST /api/v1/workflows/{id}/activate)
curl -X POST http://localhost:5678/api/v1/workflows/WORKFLOW_ID/activate \
  -H "X-N8N-API-KEY: YOUR_API_KEY"

# Deactivate workflow (POST /api/v1/workflows/{id}/deactivate)
curl -X POST http://localhost:5678/api/v1/workflows/WORKFLOW_ID/deactivate \
  -H "X-N8N-API-KEY: YOUR_API_KEY"
```

### Credential Management

```bash
# Create credential (POST /api/v1/credentials)
curl -X POST http://localhost:5678/api/v1/credentials \
  -H "Content-Type: application/json" \
  -H "X-N8N-API-KEY: YOUR_API_KEY" \
  -d '{
    "name": "PostgreSQL Demo",
    "type": "postgres",
    "data": {
      "host": "postgres",
      "port": 5432,
      "database": "n8n",
      "user": "n8n",
      "password": "n8n"
    }
  }'

# List credentials (GET /api/v1/credentials)
curl http://localhost:5678/api/v1/credentials \
  -H "X-N8N-API-KEY: YOUR_API_KEY"
```

## Authentication

### API Key Authentication

Most API endpoints require an API key in the `X-N8N-API-KEY` header.

### Initial Setup Mode

When n8n is first started, it may allow some operations without authentication during the initial setup phase.

## Demo Setup Strategy

Based on the available commands and API endpoints, here's the recommended approach:

### 1. Use CLI for Import Operations

```bash
# Import workflows (works without API key)
docker compose exec n8n n8n import:workflow --separate --input=/home/node/.n8n/workflows/

# Import credentials (works without API key)
docker compose exec n8n n8n import:credentials --input=/home/node/.n8n/credentials/demo-credentials.json

# List workflows to get IDs
docker compose exec n8n n8n list:workflow
```

### 2. Use API for Management Operations

```bash
# Create projects and users via API
# Activate/deactivate workflows via API
# Manage user permissions via API
```

### 3. Hybrid Approach

The setup script uses both CLI commands (for imports) and API calls (for user/project management) to provide the most robust setup experience.

## Error Handling

### Common Issues

1. **"Command not found"** - The CLI command doesn't exist
2. **"Unauthorized"** - API key required or invalid
3. **"Not Found"** - Resource doesn't exist
4. **"Conflict"** - Resource already exists

### Fallback Strategies

1. Try CLI first, fall back to API
2. Try without authentication first (initial setup mode)
3. Provide manual setup instructions if automated setup fails

## Security Considerations

### API Key Management

- Never hardcode API keys in scripts
- Use environment variables for API keys
- Rotate API keys regularly in production

### Demo Environment

- Use placeholder credentials for demo
- Don't expose real API keys in examples
- Provide clear instructions for production setup

This reference ensures the setup scripts use only available commands and proper API endpoints.
