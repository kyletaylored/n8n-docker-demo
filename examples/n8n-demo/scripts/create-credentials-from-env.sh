#!/bin/bash

# Create n8n Credentials from Environment Variables
# This script reads API keys from .env file and creates n8n credentials via API

set -e

echo "🔑 Creating n8n Credentials from Environment Variables"
echo "====================================================="

# Configuration
N8N_URL="http://localhost:5678"
API_BASE="$N8N_URL/api/v1"
ENV_FILE=".env"

# Check if .env file exists
if [ ! -f "$ENV_FILE" ]; then
    echo "❌ .env file not found. Please create one from env.example"
    exit 1
fi

# Load environment variables from .env file
echo "📋 Loading environment variables from $ENV_FILE..."
set -a
source "$ENV_FILE"
set +a

# Function to check if n8n is ready
check_n8n() {
    if ! curl -f "$N8N_URL" > /dev/null 2>&1; then
        echo "❌ n8n is not running at $N8N_URL"
        echo "   Please start n8n first: docker compose up -d"
        exit 1
    fi
    echo "✅ n8n is running"
}

# Function to create credential via API (without authentication for initial setup)
create_credential() {
    local name="$1"
    local type="$2"
    local data="$3"
    
    echo "🔧 Creating credential: $name (type: $type)"
    
    local payload=$(cat <<EOF
{
  "name": "$name",
  "type": "$type",
  "data": $data
}
EOF
)
    
    # Try to create credential via API
    local response=$(docker compose exec -T n8n curl -s -X POST "$API_BASE/credentials" \
        -H "Content-Type: application/json" \
        -d "$payload" 2>/dev/null || echo "")
    
    if echo "$response" | grep -q '"id"'; then
        local cred_id=$(echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        echo "✅ Credential created with ID: $cred_id"
        return 0
    else
        echo "⚠️  API creation failed, trying CLI import method..."
        return 1
    fi
}

# Function to create credential JSON file for CLI import
create_credential_file() {
    local filename="$1"
    local name="$2"
    local type="$3"
    local data="$4"
    
    cat > "/tmp/$filename" <<EOF
{
  "name": "$name",
  "type": "$type",
  "data": $data
}
EOF
    
    echo "📄 Created credential file: /tmp/$filename"
}

# Function to import credential via CLI
import_credential_cli() {
    local filename="$1"
    
    echo "📥 Importing credential via CLI..."
    
    # Copy file to container
    docker cp "/tmp/$filename" n8n:/tmp/
    
    # Import via CLI
    if docker compose exec -T n8n n8n import:credentials --input="/tmp/$filename" 2>/dev/null; then
        echo "✅ Credential imported successfully via CLI"
        # Clean up
        docker compose exec -T n8n rm -f "/tmp/$filename"
        rm -f "/tmp/$filename"
        return 0
    else
        echo "❌ CLI import failed"
        rm -f "/tmp/$filename"
        return 1
    fi
}

# Check if n8n is running
check_n8n

echo ""
echo "🔧 Creating credentials from environment variables..."
echo ""

# Track success/failure
CREATED=0
FAILED=0

# 1. OpenWeather API Credential
if [ -n "$OPENWEATHER_API_KEY" ] && [ "$OPENWEATHER_API_KEY" != "your_openweather_api_key_here" ]; then
    echo "🌤️  Processing OpenWeather API credential..."
    
    # OpenWeather uses httpHeaderAuth credential type
    DATA=$(cat <<EOF
{
  "name": "Authorization",
  "value": "$OPENWEATHER_API_KEY"
}
EOF
)
    
    if ! create_credential "OpenWeather API" "httpHeaderAuth" "$DATA"; then
        # Fallback to CLI import
        create_credential_file "openweather.json" "OpenWeather API" "httpHeaderAuth" "$DATA"
        if import_credential_cli "openweather.json"; then
            CREATED=$((CREATED + 1))
        else
            FAILED=$((FAILED + 1))
        fi
    else
        CREATED=$((CREATED + 1))
    fi
else
    echo "⏭️  Skipping OpenWeather API (not configured in .env)"
fi

echo ""

# 2. News API Credential
if [ -n "$NEWS_API_KEY" ] && [ "$NEWS_API_KEY" != "your_news_api_key_here" ]; then
    echo "📰 Processing News API credential..."
    
    # News API uses httpHeaderAuth credential type
    DATA=$(cat <<EOF
{
  "name": "X-Api-Key",
  "value": "$NEWS_API_KEY"
}
EOF
)
    
    if ! create_credential "News API" "httpHeaderAuth" "$DATA"; then
        create_credential_file "newsapi.json" "News API" "httpHeaderAuth" "$DATA"
        if import_credential_cli "newsapi.json"; then
            CREATED=$((CREATED + 1))
        else
            FAILED=$((FAILED + 1))
        fi
    else
        CREATED=$((CREATED + 1))
    fi
else
    echo "⏭️  Skipping News API (not configured in .env)"
fi

echo ""

# 3. Slack Bot OAuth Token
if [ -n "$SLACK_BOT_OAUTH_TOKEN" ] && [ "$SLACK_BOT_OAUTH_TOKEN" != "your_slack_bot_oauth_token_here" ]; then
    echo "💬 Processing Slack Bot OAuth credential..."
    
    # Slack uses slackOAuth2Api credential type
    DATA=$(cat <<EOF
{
  "accessToken": "$SLACK_BOT_OAUTH_TOKEN"
}
EOF
)
    
    if ! create_credential "Slack Bot" "slackOAuth2Api" "$DATA"; then
        create_credential_file "slack.json" "Slack Bot" "slackOAuth2Api" "$DATA"
        if import_credential_cli "slack.json"; then
            CREATED=$((CREATED + 1))
        else
            FAILED=$((FAILED + 1))
        fi
    else
        CREATED=$((CREATED + 1))
    fi
else
    echo "⏭️  Skipping Slack Bot (not configured in .env)"
fi

echo ""

# 4. PostgreSQL Credential (from env vars)
echo "🐘 Processing PostgreSQL credential..."
DATA=$(cat <<EOF
{
  "host": "postgres",
  "port": 5432,
  "database": "${POSTGRES_DB:-n8n}",
  "user": "${POSTGRES_USER:-n8n}",
  "password": "${POSTGRES_PASSWORD:-n8n}",
  "ssl": "disable"
}
EOF
)

if ! create_credential "PostgreSQL Demo" "postgres" "$DATA"; then
    create_credential_file "postgres.json" "PostgreSQL Demo" "postgres" "$DATA"
    if import_credential_cli "postgres.json"; then
        CREATED=$((CREATED + 1))
    else
        FAILED=$((FAILED + 1))
    fi
else
    CREATED=$((CREATED + 1))
fi

echo ""

# 5. Redis Credential (from env vars)
echo "🔴 Processing Redis credential..."
DATA=$(cat <<EOF
{
  "host": "${REDIS_HOST:-redis}",
  "port": ${REDIS_PORT:-6379},
  "database": 0
}
EOF
)

if ! create_credential "Redis Demo" "redis" "$DATA"; then
    create_credential_file "redis.json" "Redis Demo" "redis" "$DATA"
    if import_credential_cli "redis.json"; then
        CREATED=$((CREATED + 1))
    else
        FAILED=$((FAILED + 1))
    fi
else
    CREATED=$((CREATED + 1))
fi

echo ""

# 6. MongoDB Credential (from env vars)
echo "🍃 Processing MongoDB credential..."
DATA=$(cat <<EOF
{
  "connectionString": "mongodb://${MONGO_USERNAME:-admin}:${MONGO_PASSWORD:-password}@mongodb:27017/demo?authSource=admin"
}
EOF
)

if ! create_credential "MongoDB Demo" "mongoDb" "$DATA"; then
    create_credential_file "mongodb.json" "MongoDB Demo" "mongoDb" "$DATA"
    if import_credential_cli "mongodb.json"; then
        CREATED=$((CREATED + 1))
    else
        FAILED=$((FAILED + 1))
    fi
else
    CREATED=$((CREATED + 1))
fi

echo ""
echo "🎉 Credential Creation Complete!"
echo "================================"
echo ""
echo "📊 Summary:"
echo "  • Successfully created: $CREATED credentials"
[ $FAILED -gt 0 ] && echo "  • Failed: $FAILED credentials"
echo ""
echo "🔧 Next Steps:"
echo "  1. Access n8n at $N8N_URL"
echo "  2. Go to Settings → Credentials to verify"
echo "  3. Update workflow nodes to use these credentials"
echo "  4. Test workflows with real API data"
echo ""
echo "💡 Tip: You can re-run this script anytime to update credentials"
echo "   after modifying your .env file"
echo ""
