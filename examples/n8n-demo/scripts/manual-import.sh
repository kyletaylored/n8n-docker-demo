#!/bin/bash

# Manual Import Script for n8n Demo Workflows
# Use this script if the automatic import in setup-demo.sh fails

echo "🔧 Manual Import Script for n8n Demo Workflows"
echo "=============================================="

# Check if n8n is running
if ! curl -f http://localhost:5678 > /dev/null 2>&1; then
    echo "❌ n8n is not running. Please start it first with: docker compose up -d"
    exit 1
fi

echo "📋 Available import options:"
echo "1. Import all workflows"
echo "2. Import credentials only"
echo "3. Import specific workflow"
echo "4. Create demo user and project"
echo "5. Activate all workflows"
echo "6. Deactivate all workflows"
echo ""

read -p "Select option (1-6): " option

case $option in
    1)
        echo "📋 Importing all workflows..."
        docker compose exec n8n n8n import:workflow --separate --input=/home/node/.n8n/workflows/
        echo "✅ Workflows imported"
        ;;
    2)
        echo "🔑 Importing credentials..."
        docker compose exec n8n n8n import:credentials --input=/home/node/.n8n/credentials/demo-credentials.json
        echo "✅ Credentials imported"
        ;;
    3)
        echo "📁 Available workflows:"
        ls -1 workflows/*.json | sed 's/workflows\//  /' | sed 's/.json//'
        echo ""
        read -p "Enter workflow filename (without .json): " workflow_name
        docker compose exec n8n n8n import:workflow --input=/home/node/.n8n/workflows/${workflow_name}.json
        echo "✅ Workflow imported"
        ;;
    4)
        echo "👤 Creating demo user and project..."
        docker compose exec n8n n8n user:create --email=demo@example.com --firstName=Demo --lastName=User --password=demo123
        docker compose exec n8n n8n project:create --name="Demo Workflows"
        echo "✅ Demo user and project created"
        ;;
    5)
        echo "▶️  Activating all workflows..."
        docker compose exec n8n n8n update:workflow --all --active=true
        echo "✅ All workflows activated"
        ;;
    6)
        echo "⏸️  Deactivating all workflows..."
        docker compose exec n8n n8n update:workflow --all --active=false
        echo "✅ All workflows deactivated"
        ;;
    *)
        echo "❌ Invalid option"
        exit 1
        ;;
esac

echo ""
echo "🎉 Manual import completed!"
echo ""
echo "📊 Next steps:"
echo "  • Access n8n: http://localhost:5678"
echo "  • Login: demo@example.com / demo123"
echo "  • Check workflows are running"
echo ""
