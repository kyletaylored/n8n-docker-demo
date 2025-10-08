#!/bin/bash
set -e

N8N_HOST="${N8N_HOST:-n8n}"
N8N_PORT="${N8N_PORT:-5678}"
N8N_API_KEY="${N8N_API_KEY}"

if [ -z "$N8N_API_KEY" ]; then
    echo "Error: N8N_API_KEY not set, cannot activate workflows"
    exit 1
fi

echo "Activating all workflows..."

# Get all workflows
WORKFLOWS=$(curl -s \
    "http://${N8N_HOST}:${N8N_PORT}/api/v1/workflows" \
    -H "X-N8N-API-KEY: ${N8N_API_KEY}")

# Check if we got workflows
if ! echo "$WORKFLOWS" | jq -e '.data' > /dev/null 2>&1; then
    echo "Warning: Could not retrieve workflows"
    exit 0
fi

WORKFLOW_COUNT=$(echo "$WORKFLOWS" | jq -r '.data | length')
echo "Found $WORKFLOW_COUNT workflows to activate"

# Activate each workflow that isn't already active
echo "$WORKFLOWS" | jq -r '.data[] | "\(.id)|\(.name)|\(.active)"' | while IFS='|' read -r id name active; do
    if [ "$active" = "true" ]; then
        echo "  $name: already active"
    else
        echo "  $name: activating..."
        
        RESPONSE=$(curl -s -w "\n%{http_code}" \
            -X PATCH "http://${N8N_HOST}:${N8N_PORT}/api/v1/workflows/${id}" \
            -H "X-N8N-API-KEY: ${N8N_API_KEY}" \
            -H "Content-Type: application/json" \
            -d "{\"active\": true}")
        
        HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
        
        if [ "$HTTP_CODE" = "200" ]; then
            echo "    Activated successfully"
        else
            echo "    Failed (HTTP $HTTP_CODE)"
        fi
    fi
done

echo "Workflow activation complete"

