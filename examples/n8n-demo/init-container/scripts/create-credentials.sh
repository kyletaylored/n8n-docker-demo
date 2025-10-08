#!/bin/bash
set -e

N8N_HOST="${N8N_HOST:-n8n}"
N8N_PORT="${N8N_PORT:-5678}"
N8N_API_KEY="${N8N_API_KEY}"

# Function to check if credential already exists
credential_exists() {
    local name="$1"
    
    if [ -z "$N8N_API_KEY" ]; then
        echo "Warning: N8N_API_KEY not set, cannot check existing credentials"
        return 1
    fi
    
    RESPONSE=$(curl -s \
        "http://${N8N_HOST}:${N8N_PORT}/api/v1/credentials" \
        -H "X-N8N-API-KEY: ${N8N_API_KEY}" 2>/dev/null || echo "")
    
    if echo "$RESPONSE" | jq -e ".data[] | select(.name == \"$name\")" > /dev/null 2>&1; then
        return 0
    fi
    return 1
}

# Function to create credential
create_credential() {
    local name="$1"
    local type="$2"
    local data="$3"
    
    if [ -z "$N8N_API_KEY" ]; then
        echo "Warning: N8N_API_KEY not set, skipping credential creation"
        return 1
    fi
    
    if credential_exists "$name"; then
        echo "  Credential '$name' already exists, skipping"
        return 0
    fi
    
    echo "  Creating credential: $name"
    
    RESPONSE=$(curl -s -w "\n%{http_code}" \
        -X POST "http://${N8N_HOST}:${N8N_PORT}/api/v1/credentials" \
        -H "X-N8N-API-KEY: ${N8N_API_KEY}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"${name}\",
            \"type\": \"${type}\",
            \"data\": ${data}
        }")
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    
    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
        echo "    Created successfully"
        return 0
    else
        echo "    Failed (HTTP $HTTP_CODE)"
        return 1
    fi
}

echo "Creating credentials from environment variables..."

# OpenWeather API
if [ -n "$OPENWEATHER_API_KEY" ]; then
    create_credential \
        "OpenWeather API" \
        "httpHeaderAuth" \
        "{\"name\": \"appid\", \"value\": \"${OPENWEATHER_API_KEY}\"}"
else
    echo "  Skipping OpenWeather API (OPENWEATHER_API_KEY not set)"
fi

# News API
if [ -n "$NEWS_API_KEY" ]; then
    create_credential \
        "News API" \
        "httpHeaderAuth" \
        "{\"name\": \"X-Api-Key\", \"value\": \"${NEWS_API_KEY}\"}"
else
    echo "  Skipping News API (NEWS_API_KEY not set)"
fi

# Slack OAuth2
if [ -n "$SLACK_OAUTH_TOKEN" ]; then
    create_credential \
        "Slack" \
        "slackOAuth2Api" \
        "{\"oauthTokenData\": {\"access_token\": \"${SLACK_OAUTH_TOKEN}\"}}"
else
    echo "  Skipping Slack (SLACK_OAUTH_TOKEN not set)"
fi

# PostgreSQL
if [ -n "$POSTGRES_HOST" ]; then
    create_credential \
        "PostgreSQL" \
        "postgres" \
        "{
            \"host\": \"${POSTGRES_HOST}\",
            \"port\": ${POSTGRES_PORT:-5432},
            \"database\": \"${POSTGRES_DB:-n8n}\",
            \"user\": \"${POSTGRES_USER:-n8n}\",
            \"password\": \"${POSTGRES_PASSWORD}\",
            \"ssl\": \"disable\"
        }"
else
    echo "  Skipping PostgreSQL (POSTGRES_HOST not set)"
fi

# Redis
if [ -n "$REDIS_HOST" ]; then
    REDIS_PASSWORD_JSON=""
    if [ -n "$REDIS_PASSWORD" ]; then
        REDIS_PASSWORD_JSON=", \"password\": \"${REDIS_PASSWORD}\""
    fi
    
    create_credential \
        "Redis" \
        "redis" \
        "{
            \"host\": \"${REDIS_HOST}\",
            \"port\": ${REDIS_PORT:-6379},
            \"database\": ${REDIS_DB:-0}${REDIS_PASSWORD_JSON}
        }"
else
    echo "  Skipping Redis (REDIS_HOST not set)"
fi

# MongoDB
if [ -n "$MONGODB_HOST" ]; then
    MONGODB_USER_JSON=""
    if [ -n "$MONGODB_USER" ]; then
        MONGODB_USER_JSON="\"user\": \"${MONGODB_USER}\", \"password\": \"${MONGODB_PASSWORD}\","
    fi
    
    create_credential \
        "MongoDB" \
        "mongoDb" \
        "{
            ${MONGODB_USER_JSON}
            \"host\": \"${MONGODB_HOST}\",
            \"port\": ${MONGODB_PORT:-27017},
            \"database\": \"${MONGODB_DATABASE:-n8n}\"
        }"
else
    echo "  Skipping MongoDB (MONGODB_HOST not set)"
fi

echo "Credential creation complete"

