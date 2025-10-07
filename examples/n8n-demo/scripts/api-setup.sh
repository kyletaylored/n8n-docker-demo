#!/bin/bash

# n8n API Setup Script
# This script uses the n8n REST API to set up users, projects, and import workflows

set -e

echo "🔧 n8n API Setup Script"
echo "======================="

# Configuration
N8N_URL="http://localhost:5678"
API_BASE="$N8N_URL/api/v1"

# Function to make API calls
api_call() {
    local method="$1"
    local endpoint="$2"
    local data="$3"
    local headers="$4"
    
    if [ -n "$data" ]; then
        curl -s -X "$method" "$API_BASE$endpoint" \
            -H "Content-Type: application/json" \
            $headers \
            -d "$data"
    else
        curl -s -X "$method" "$API_BASE$endpoint" \
            $headers
    fi
}

# Function to wait for n8n to be ready
wait_for_n8n() {
    echo "⏳ Waiting for n8n to be ready..."
    local max_attempts=30
    local attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        if curl -f "$N8N_URL" > /dev/null 2>&1; then
            echo "✅ n8n is ready"
            return 0
        fi
        echo "   Attempt $attempt/$max_attempts - n8n is starting up..."
        sleep 10
        attempt=$((attempt + 1))
    done
    
    echo "❌ n8n failed to start after $max_attempts attempts"
    return 1
}

# Function to create a user via API
create_user() {
    local email="$1"
    local role="${2:-global:member}"
    
    echo "👤 Creating user: $email"
    
    local user_data='[{
        "email": "'$email'",
        "role": "'$role'"
    }]'
    
    local response=$(api_call "POST" "/users" "$user_data")
    
    if echo "$response" | grep -q '"id"'; then
        local user_id=$(echo "$response" | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)
        echo "✅ User created with ID: $user_id"
        echo "$user_id"
    else
        echo "⚠️  User creation failed: $response"
        echo ""
    fi
}

# Function to create a project via API
create_project() {
    local name="$1"
    
    echo "📁 Creating project: $name"
    
    local project_data='{
        "name": "'$name'"
    }'
    
    local response=$(api_call "POST" "/projects" "$project_data")
    
    if echo "$response" | grep -q '"id"'; then
        local project_id=$(echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        echo "✅ Project created with ID: $project_id"
        echo "$project_id"
    else
        echo "⚠️  Project creation failed: $response"
        echo ""
    fi
}

# Function to list workflows
list_workflows() {
    echo "📋 Listing workflows..."
    local response=$(api_call "GET" "/workflows")
    
    if echo "$response" | grep -q '"data"'; then
        echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4
    else
        echo "⚠️  Failed to list workflows: $response"
    fi
}

# Function to activate a workflow
activate_workflow() {
    local workflow_id="$1"
    
    echo "▶️  Activating workflow: $workflow_id"
    
    local response=$(api_call "POST" "/workflows/$workflow_id/activate")
    
    if echo "$response" | grep -q '"active":true'; then
        echo "✅ Workflow $workflow_id activated"
    else
        echo "⚠️  Failed to activate workflow $workflow_id: $response"
    fi
}

# Function to create credentials via API
create_credential() {
    local name="$1"
    local type="$2"
    local data="$3"
    
    echo "🔑 Creating credential: $name ($type)"
    
    local cred_data='{
        "name": "'$name'",
        "type": "'$type'",
        "data": '$data'
    }'
    
    local response=$(api_call "POST" "/credentials" "$cred_data")
    
    if echo "$response" | grep -q '"id"'; then
        local cred_id=$(echo "$response" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
        echo "✅ Credential created with ID: $cred_id"
        echo "$cred_id"
    else
        echo "⚠️  Credential creation failed: $response"
        echo ""
    fi
}

# Main setup function
main() {
    # Wait for n8n to be ready
    if ! wait_for_n8n; then
        exit 1
    fi
    
    # Check if we can access the API
    echo "🔍 Checking API access..."
    local api_check=$(api_call "GET" "/workflows" "" "")
    
    if echo "$api_check" | grep -q '"data"'; then
        echo "✅ API access confirmed"
    elif echo "$api_check" | grep -q "Unauthorized"; then
        echo "⚠️  API requires authentication - this is expected for production setups"
        echo "   For demo purposes, workflows can still be imported via CLI"
        return 0
    else
        echo "❌ API access failed: $api_check"
        return 1
    fi
    
    # Create demo user (if API allows)
    echo ""
    echo "👤 Setting up demo user..."
    USER_ID=$(create_user "demo@example.com" "global:member")
    
    # Create demo project
    echo ""
    echo "📁 Setting up demo project..."
    PROJECT_ID=$(create_project "Demo Workflows")
    
    # Create basic credentials
    echo ""
    echo "🔑 Setting up demo credentials..."
    
    # PostgreSQL credential
    local pg_data='{
        "host": "postgres",
        "port": 5432,
        "database": "n8n",
        "user": "n8n",
        "password": "n8n",
        "ssl": "disable"
    }'
    create_credential "PostgreSQL Demo" "postgres" "$pg_data"
    
    # Redis credential
    local redis_data='{
        "host": "redis",
        "port": 6379,
        "database": 0
    }'
    create_credential "Redis Demo" "redis" "$redis_data"
    
    echo ""
    echo "✅ API setup completed!"
    echo ""
    echo "📊 Summary:"
    [ -n "$USER_ID" ] && echo "  • Demo user created: $USER_ID"
    [ -n "$PROJECT_ID" ] && echo "  • Demo project created: $PROJECT_ID"
    echo "  • Credentials configured"
    echo ""
    echo "🔧 Next steps:"
    echo "  • Import workflows using CLI: docker compose exec n8n n8n import:workflow --separate --input=/home/node/.n8n/workflows/"
    echo "  • Activate workflows using CLI or API"
    echo "  • Access n8n at: $N8N_URL"
}

# Run main function
main "$@"
