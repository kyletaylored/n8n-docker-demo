#!/bin/bash
set -e

N8N_HOST="${N8N_HOST:-n8n}"
N8N_PORT="${N8N_PORT:-5678}"
N8N_OWNER_EMAIL="${N8N_OWNER_EMAIL:-admin@example.com}"
N8N_OWNER_PASSWORD="${N8N_OWNER_PASSWORD:-admin}"
N8N_OWNER_FIRST_NAME="${N8N_OWNER_FIRST_NAME:-Admin}"
N8N_OWNER_LAST_NAME="${N8N_OWNER_LAST_NAME:-User}"

# Check if owner already exists by trying to get users
RESPONSE=$(curl -s -w "\n%{http_code}" \
    "http://${N8N_HOST}:${N8N_PORT}/api/v1/owner" \
    -H "Content-Type: application/json" 2>/dev/null || echo "000")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "Owner already exists, skipping setup"
    exit 0
fi

echo "Creating owner user: ${N8N_OWNER_EMAIL}"

# Create owner
RESPONSE=$(curl -s -w "\n%{http_code}" \
    -X POST "http://${N8N_HOST}:${N8N_PORT}/api/v1/owner" \
    -H "Content-Type: application/json" \
    -d "{
        \"email\": \"${N8N_OWNER_EMAIL}\",
        \"password\": \"${N8N_OWNER_PASSWORD}\",
        \"firstName\": \"${N8N_OWNER_FIRST_NAME}\",
        \"lastName\": \"${N8N_OWNER_LAST_NAME}\"
    }")

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n -1)

if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "Owner created successfully"
else
    echo "Failed to create owner. HTTP $HTTP_CODE"
    echo "Response: $BODY"
    exit 1
fi

