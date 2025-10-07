# n8n Integration Development & Demo Repository

This repository provides comprehensive resources for developing Datadog agent-based integrations, with a complete n8n demo environment for testing and development.

**Quick Navigation:** [Getting Started](getting-started/README.md) | [n8n Demo](examples/n8n-demo/README.md) | [Best Practices](documentation/best-practices.md) | [Security](SECURITY.md) | [Full Overview](REPOSITORY_OVERVIEW.md)

## Repository Purpose

This repository serves two main purposes:

1. **Datadog Integration Development** - Templates, examples, and best practices for building Datadog agent-based integrations
2. **n8n Demo Environment** - A fully-featured n8n demo setup with workflow examples, monitoring, and Datadog integration capabilities

## Repository Structure

```
development-guide/
├── README.md                           # This file
├── CLAUDE.md                           # AI assistant development guide
├── getting-started/
│   ├── README.md                       # Quick start guide for Datadog integrations
│   └── setup-environment.md            # Environment setup instructions
├── examples/
│   ├── http-api/                       # HTTP API integration example
│   └── n8n-demo/                       # Complete n8n demo environment ⭐
├── templates/
│   └── basic-integration/              # Basic Datadog integration template
├── documentation/
│   ├── best-practices.md               # Development best practices
│   ├── n8n-public-api.json             # n8n API specification (JSON)
│   └── n8n-public-api.yaml             # n8n API specification (YAML)
├── code-snippets/
│   ├── error-handling/                 # Error handling patterns
│   └── metrics-collection/             # Metric collection patterns
└── tools/
    └── validation-scripts/             # Development validation tools
```

## Quick Start

### For n8n Demo Environment

Get a complete n8n environment running with monitoring in minutes:

```bash
# Navigate to the n8n demo
cd examples/n8n-demo

# Run the automated setup
chmod +x setup-demo.sh
./setup-demo.sh
```

This will start:

- n8n workflow automation platform
- PostgreSQL, Redis, MongoDB databases
- Elasticsearch for search and analytics
- Prometheus + Grafana for monitoring
- 6 demo workflows generating data
- Automated credential management

**Access n8n:** http://localhost:5678

**Documentation:**

- [Complete Demo Guide](examples/n8n-demo/README.md)
- [Quick Start (5 min)](examples/n8n-demo/QUICK_START.md)
- [Detailed Setup](examples/n8n-demo/SETUP_GUIDE.md)
- [Credentials Management](examples/n8n-demo/CREDENTIALS_GUIDE.md)
- [Demo Workflows](examples/n8n-demo/DEMO_WORKFLOWS.md)

### For Datadog Integration Development

Start building Datadog integrations:

```bash
# Install Datadog development toolkit
pip install ddev

# Create a new integration
ddev create my-integration

# Or use our templates
cp -r templates/basic-integration my-integration
```

**Full Guide:** [Getting Started with Datadog Integrations](getting-started/README.md)

## Documentation

### n8n Demo Environment

- **[Quick Start Guide](examples/n8n-demo/QUICK_START.md)** - Get running in 5 minutes
- **[Setup Guide](examples/n8n-demo/SETUP_GUIDE.md)** - Detailed setup instructions
- **[Credentials Guide](examples/n8n-demo/CREDENTIALS_GUIDE.md)** - API key and credential management
- **[Demo Workflows](examples/n8n-demo/DEMO_WORKFLOWS.md)** - Workflow documentation
- **[API Reference](examples/n8n-demo/API_REFERENCE.md)** - n8n CLI and API reference

### Datadog Integration Development

- **[Best Practices](documentation/best-practices.md)** - Development guidelines and patterns
- **[HTTP API Example](examples/http-api/)** - Complete HTTP API integration example
- **[Basic Template](templates/basic-integration/)** - Starter template for new integrations
- **[CLAUDE.md](CLAUDE.md)** - AI-assisted development guide

## Use Cases

### n8n Demo Environment

Perfect for:

- **Testing Datadog Integrations** - Generate realistic workflow data for integration testing
- **Learning n8n** - Explore workflow automation with working examples
- **Development** - Local n8n environment with full monitoring stack
- **Demos** - Showcase workflow automation and monitoring capabilities
- **CI/CD Testing** - Automated setup for integration tests

### Datadog Integration Development

Perfect for:

- **Building Custom Integrations** - Monitor n8n or other services
- **Learning Agent Development** - Examples and templates to get started
- **Contributing to Datadog** - Follow best practices for community integrations
- **Internal Monitoring** - Create custom checks for your infrastructure

## Key Features

### n8n Demo Environment

- **🚀 One-Command Setup** - Fully automated installation and configuration
- **🔑 Credential Management** - Automatic credential creation from environment variables
- **📊 6 Demo Workflows** - Weather, news, crypto, health checks, webhooks, file processing
- **💾 Full Database Stack** - PostgreSQL, Redis, MongoDB, Elasticsearch
- **📈 Monitoring Built-in** - Prometheus + Grafana dashboards
- **🔄 Auto-Activation** - All workflows start generating data immediately
- **🐳 Docker-Based** - Easy cleanup and reproducible environments

### Datadog Integration Development

- **📝 Templates** - Pre-built templates for common integration types
- **🔍 Examples** - Real-world integration examples with best practices
- **🧪 Testing Patterns** - Unit test examples and testing utilities
- **📊 Metrics Collection** - Proven patterns for collecting and submitting metrics
- **⚠️ Error Handling** - Robust error handling patterns
- **🤖 AI-Assisted** - CLAUDE.md guide for AI-powered development

## ️ Technology Stack

### n8n Demo

| Component          | Technology     | Purpose                               |
| ------------------ | -------------- | ------------------------------------- |
| Workflow Engine    | n8n            | Automation and workflow orchestration |
| Primary Database   | PostgreSQL     | Structured data storage               |
| Cache/Queue        | Redis          | Caching and message queuing           |
| Document Store     | MongoDB        | Document-based storage                |
| Search             | Elasticsearch  | Full-text search and analytics        |
| Metrics            | Prometheus     | Metrics collection and storage        |
| Visualization      | Grafana        | Metrics dashboards and alerts         |
| Container Platform | Docker Compose | Service orchestration                 |

### Datadog Integration

| Component        | Technology              | Purpose                      |
| ---------------- | ----------------------- | ---------------------------- |
| Language         | Python 3.8+             | Integration development      |
| Framework        | Datadog Agent Check API | Agent integration framework  |
| Testing          | pytest                  | Unit and integration testing |
| Development Tool | ddev                    | Datadog development toolkit  |
| Packaging        | Python wheels           | Distribution format          |

## Detailed Guides

### Getting Started with n8n Demo

1. **[Quick Start](examples/n8n-demo/QUICK_START.md)** - Fastest way to get running
2. **[Credentials Setup](examples/n8n-demo/CREDENTIALS_GUIDE.md)** - Configure API keys
3. **[Workflow Overview](examples/n8n-demo/DEMO_WORKFLOWS.md)** - Understand the demo workflows
4. **[Troubleshooting](examples/n8n-demo/SETUP_GUIDE.md#troubleshooting)** - Common issues and solutions

### Getting Started with Datadog Integrations

1. **[Environment Setup](getting-started/setup-environment.md)** - Configure your development environment
2. **[First Integration](getting-started/README.md)** - Build your first integration
3. **[Best Practices](documentation/best-practices.md)** - Follow proven patterns
4. **[HTTP API Example](examples/http-api/)** - Learn from a complete example

## Contributing

This repository is designed to be a living resource. Contributions are welcome!

### Adding New Examples

```bash
# Create a new example directory
mkdir -p examples/my-example

# Add your code and documentation
# Include README.md with setup instructions
```

### Improving Documentation

- Fix typos or unclear instructions
- Add missing examples or use cases
- Update outdated information
- Add troubleshooting tips

### Sharing Workflows

```bash
# Export your n8n workflow
docker compose exec n8n n8n export:workflow --id=<workflow-id> --output=/tmp/my-workflow.json

# Copy to workflows directory
docker cp n8n:/tmp/my-workflow.json ./examples/n8n-demo/workflows/

# Document it in DEMO_WORKFLOWS.md
```

## Troubleshooting

### n8n Demo Issues

**Port conflicts:**

```bash
# Check what's using the port
lsof -i :5678

# Change port in .env
HOST_PORT=5679
```

**Services not starting:**

```bash
# Check logs
docker compose logs -f

# Restart services
docker compose restart
```

**No data in workflows:**

```bash
# Check workflow status
docker compose exec n8n n8n list:workflow

# Activate workflows
docker compose exec n8n n8n update:workflow --all --active=true
```

### Datadog Integration Issues

**Integration not loading:**

```bash
# Check agent logs
datadog-agent check my-integration

# Verify configuration
ddev validate config my-integration
```

**Metrics not appearing:**

```bash
# Check agent status
datadog-agent status

# Verify metric namespace
# Should match __NAMESPACE__ in check.py
```

## Monitoring n8n with Datadog

The n8n demo environment is designed to be monitored with Datadog. Key metrics to track:

- **Workflow Executions** - Success/failure rates
- **Database Performance** - Query times, connection pools
- **Cache Hit Rates** - Redis performance
- **API Response Times** - External API latencies
- **Resource Usage** - CPU, memory, disk I/O

See [CLAUDE.md](CLAUDE.md) for guidance on building a Datadog integration for n8n.

## External Resources

### n8n Resources

- [n8n Documentation](https://docs.n8n.io/)
- [n8n Community](https://community.n8n.io/)
- [n8n GitHub](https://github.com/n8n-io/n8n)
- [n8n API Documentation](https://docs.n8n.io/api/)

### Datadog Resources

- [Datadog Agent Development](https://docs.datadoghq.com/developers/)
- [Integration Development Guide](https://docs.datadoghq.com/developers/integrations/)
- [Agent Check API Reference](https://datadoghq.dev/integrations-core/base/checks/)
- [Community Integrations](https://github.com/DataDog/integrations-extras)

## License

This repository contains examples and templates for development purposes. Please refer to individual components for their respective licenses:

- n8n: [Fair-code license](https://github.com/n8n-io/n8n/blob/master/LICENSE.md)
- Datadog Agent: [Apache 2.0](https://github.com/DataDog/datadog-agent/blob/main/LICENSE)

## What's Next?

### For n8n Demo Users

1. Run the demo environment
2. Explore the 6 demo workflows
3. Add your own API keys for live data
4. Create custom workflows
5. Set up Grafana dashboards
6. Build a Datadog integration to monitor n8n

### For Datadog Integration Developers

1. Set up your development environment
2. Review the examples and templates
3. Build your first integration
4. Test with the n8n demo environment
5. Follow best practices
6. Contribute back to the community

---

**Ready to get started?** Jump to the [n8n Quick Start](examples/n8n-demo/QUICK_START.md) or [Datadog Getting Started](getting-started/README.md) guide!
