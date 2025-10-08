#!/bin/bash
set -e

N8N_HOST="${N8N_HOST:-n8n}"
N8N_PORT="${N8N_PORT:-5678}"
N8N_API_KEY="${N8N_API_KEY}"
WORKFLOW_DIR="/workflows"

if [ -z "$N8N_API_KEY" ]; then
    echo "Error: N8N_API_KEY not set, cannot import workflows"
    exit 1
fi

# Function to check if workflow already exists
workflow_exists() {
    local workflow_name="$1"
    
    RESPONSE=$(curl -s \
        "http://${N8N_HOST}:${N8N_PORT}/api/v1/workflows" \
        -H "X-N8N-API-KEY: ${N8N_API_KEY}" 2>/dev/null || echo "")
    
    if echo "$RESPONSE" | jq -e ".data[] | select(.name == \"$workflow_name\")" > /dev/null 2>&1; then
        return 0
    fi
    return 1
}

# Function to patch workflow with OpenWeather API key
patch_openweather_workflow() {
    local workflow_file="$1"
    local temp_file="${workflow_file}.tmp"
    
    # Check if this is the weather workflow and if we have the API key
    if [[ "$workflow_file" == *"weather"* ]] && [ -n "$OPENWEATHER_API_KEY" ]; then
        echo "    Patching OpenWeather API key into workflow"
        
        # Use jq to add the API key as a query parameter
        jq --arg apikey "$OPENWEATHER_API_KEY" '
            .nodes |= map(
                if .type == "n8n-nodes-base.httpRequest" and (.parameters.url // "" | contains("openweathermap")) then
                    .parameters.queryParameters = {
                        "parameters": [
                            {
                                "name": "appid",
                                "value": $apikey
                            }
                        ]
                    }
                else
                    .
                end
            )
        ' "$workflow_file" > "$temp_file"
        
        mv "$temp_file" "$workflow_file"
    fi
}

# Function to import workflow
import_workflow() {
    local workflow_file="$1"
    local workflow_name=$(jq -r '.name' "$workflow_file")
    
    if workflow_exists "$workflow_name"; then
        echo "  Workflow '$workflow_name' already exists, skipping"
        return 0
    fi
    
    echo "  Importing workflow: $workflow_name"
    
    # Create a temporary copy for patching
    local temp_workflow="/tmp/$(basename "$workflow_file")"
    cp "$workflow_file" "$temp_workflow"
    
    # Patch if needed
    patch_openweather_workflow "$temp_workflow"
    
    # Import the workflow
    RESPONSE=$(curl -s -w "\n%{http_code}" \
        -X POST "http://${N8N_HOST}:${N8N_PORT}/api/v1/workflows" \
        -H "X-N8N-API-KEY: ${N8N_API_KEY}" \
        -H "Content-Type: application/json" \
        -d @"$temp_workflow")
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    
    # Clean up temp file
    rm -f "$temp_workflow"
    
    if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
        echo "    Imported successfully"
        return 0
    else
        echo "    Failed (HTTP $HTTP_CODE)"
        BODY=$(echo "$RESPONSE" | head -n -1)
        echo "    Response: $BODY"
        return 1
    fi
}

echo "Importing workflows from $WORKFLOW_DIR..."

# Check if workflow directory exists
if [ ! -d "$WORKFLOW_DIR" ]; then
    echo "Warning: Workflow directory $WORKFLOW_DIR not found, skipping import"
    exit 0
fi

# Count workflows
WORKFLOW_COUNT=$(find "$WORKFLOW_DIR" -name "*.json" -type f | wc -l)

if [ "$WORKFLOW_COUNT" -eq 0 ]; then
    echo "No workflow files found in $WORKFLOW_DIR"
    exit 0
fi

echo "Found $WORKFLOW_COUNT workflow files"

# Import each workflow
for workflow_file in "$WORKFLOW_DIR"/*.json; do
    if [ -f "$workflow_file" ]; then
        import_workflow "$workflow_file"
    fi
done

echo "Workflow import complete"

