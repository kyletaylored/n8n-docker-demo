#!/bin/bash
set -e

N8N_HOST="${N8N_HOST:-n8n}"
N8N_PORT="${N8N_PORT:-5678}"
MAX_RETRIES=60
RETRY_INTERVAL=2

echo "Waiting for n8n at http://${N8N_HOST}:${N8N_PORT}..."

for i in $(seq 1 $MAX_RETRIES); do
    if curl -sf "http://${N8N_HOST}:${N8N_PORT}/healthz" > /dev/null 2>&1; then
        echo "n8n is ready!"
        sleep 2  # Give it a couple more seconds to fully initialize
        exit 0
    fi
    
    echo "Attempt $i/$MAX_RETRIES: n8n not ready yet, waiting ${RETRY_INTERVAL}s..."
    sleep $RETRY_INTERVAL
done

echo "ERROR: n8n did not become ready in time"
exit 1

