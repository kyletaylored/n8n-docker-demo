# Repository Overview

This document provides a high-level overview of the n8n Integration Development & Demo Repository structure and contents.

**Quick Navigation:** [Main README](README.md) | [Getting Started](getting-started/README.md) | [n8n Demo](examples/n8n-demo/README.md) | [Best Practices](documentation/best-practices.md) | [Security](SECURITY.md)

## Table of Contents

- [Purpose](#purpose)
- [Directory Structure](#directory-structure)
- [Quick Navigation](#quick-navigation)
- [Getting Started Paths](#getting-started-paths)
- [Key Features](#key-features)
- [Documentation Index](#documentation-index)

## Purpose

This repository serves as a comprehensive resource for:

1. **Datadog Integration Development** - Build agent-based integrations with templates and examples
2. **n8n Demo Environment** - Complete n8n setup for testing and learning
3. **Integration Testing** - Real-world environment for testing Datadog integrations
4. **Learning Resource** - Examples, patterns, and best practices

## Directory Structure

```
development-guide/
├── README.md                          # Main repository documentation
├── CLAUDE.md                          # AI-assisted development guide
├── REPOSITORY_OVERVIEW.md             # This file
│
├── getting-started/                   # Quick start guides
│   ├── README.md                      # Integration development quick start
│   └── setup-environment.md           # Environment setup
│
├── examples/                          # Working examples
│   ├── http-api/                      # HTTP API integration example
│   │   ├── check.py                   # Example check implementation
│   │   └── conf.yaml.example          # Example configuration
│   │
│   └── n8n-demo/                      # ⭐ Complete n8n demo environment
│       ├── README.md                  # Main demo documentation
│       ├── QUICK_START.md             # 5-minute setup guide
│       ├── SETUP_GUIDE.md             # Detailed setup instructions
│       ├── CREDENTIALS_GUIDE.md       # Credential management
│       ├── CREDENTIALS_SOLUTION.md    # Technical credential solution
│       ├── DEMO_WORKFLOWS.md          # Workflow documentation
│       ├── API_REFERENCE.md           # n8n CLI and API reference
│       ├── docker-compose.yml         # Service orchestration
│       ├── setup-demo.sh              # Automated setup script
│       ├── env.example                # Environment variables template
│       ├── workflows/                 # 6 demo workflows
│       │   ├── README.md              # Workflow overview
│       │   ├── 01-weather-monitor.json
│       │   ├── 02-system-health-check.json
│       │   ├── 03-news-aggregator.json
│       │   ├── 04-crypto-price-tracker.json
│       │   ├── 05-webhook-logger.json
│       │   └── 06-file-processor.json
│       ├── scripts/                   # Automation scripts
│       │   ├── create-credentials-from-env.sh
│       │   ├── create-database-tables.sql
│       │   ├── manual-import.sh
│       │   └── api-setup.sh
│       └── credentials/               # Demo credentials
│           └── demo-credentials.json
│
├── templates/                         # Reusable templates
│   └── basic-integration/             # Basic integration template
│       ├── check.py                   # Template check
│       ├── conf.yaml.example          # Template configuration
│       └── test_unit.py               # Template tests
│
├── documentation/                     # Reference documentation
│   ├── best-practices.md              # Development best practices
│   ├── n8n-public-api.json            # n8n API spec (JSON)
│   └── n8n-public-api.yaml            # n8n API spec (YAML)
│
├── code-snippets/                     # Reusable code patterns
│   ├── error-handling/                # Error handling examples
│   │   └── http_requests.py
│   └── metrics-collection/            # Metrics collection patterns
│       └── patterns.py
│
└── tools/                             # Development tools
    └── validation-scripts/            # Validation utilities
        └── validate_integration.py
```

## Quick Navigation

### Want to Get Started Fast?

- **[n8n Demo Quick Start](examples/n8n-demo/QUICK_START.md)** - Running in 5 minutes
- **[Getting Started Guide](getting-started/README.md)** - Build your first integration

### Need Documentation?

- **[Main README](README.md)** - Complete repository overview
- **[Best Practices](documentation/best-practices.md)** - Development guidelines
- **[CLAUDE.md](CLAUDE.md)** - AI-assisted development guide

### Looking for Code?

- **[HTTP API Example](examples/http-api/)** - Complete integration example
- **[Basic Template](templates/basic-integration/)** - Starter template
- **[Code Snippets](code-snippets/)** - Reusable patterns

### Want to Test?

- **[n8n Demo Environment](examples/n8n-demo/)** - Complete test environment
- **[Demo Workflows](examples/n8n-demo/workflows/)** - 6 working workflows

## Getting Started Paths

### Path 1: Start with n8n Demo (Recommended for Beginners)

```bash
# 1. Navigate to demo
cd examples/n8n-demo

# 2. Run automated setup
./setup-demo.sh

# 3. Access n8n
open http://localhost:5678

# 4. Explore workflows and data
```

**Time:** 5-10 minutes  
**Best For:** Learning n8n, testing integrations, seeing real data

### Path 2: Build a Datadog Integration

```bash
# 1. Review the example
cat examples/http-api/check.py

# 2. Copy the template
cp -r templates/basic-integration my-integration

# 3. Customize for your needs
# Edit my-integration/check.py

# 4. Test with n8n demo
cd examples/n8n-demo
./setup-demo.sh
```

**Time:** 30-60 minutes  
**Best For:** Building integrations, contributing to Datadog

### Path 3: Learn Best Practices

```bash
# 1. Read best practices
cat documentation/best-practices.md

# 2. Study the HTTP API example
cat examples/http-api/check.py

# 3. Review code snippets
ls code-snippets/

# 4. Use CLAUDE.md for AI assistance
cat CLAUDE.md
```

**Time:** 1-2 hours  
**Best For:** Understanding patterns, improving code quality

## Key Features

### n8n Demo Environment

| Feature                   | Description                                           |
| ------------------------- | ----------------------------------------------------- |
| **One-Command Setup**     | `./setup-demo.sh` - fully automated                   |
| **6 Demo Workflows**      | Weather, news, crypto, health checks, webhooks, files |
| **Full Stack**            | PostgreSQL, Redis, MongoDB, Elasticsearch             |
| **Monitoring**            | Prometheus + Grafana built-in                         |
| **Auto-Activation**       | Workflows start generating data immediately           |
| **Credential Management** | Automatic creation from environment variables         |
| **Docker-Based**          | Easy cleanup and reproducible                         |

### Datadog Integration Development

| Feature                 | Description                                  |
| ----------------------- | -------------------------------------------- |
| **Templates**           | Pre-built templates for common patterns      |
| **Examples**            | Real-world HTTP API integration              |
| **Code Snippets**       | Reusable error handling and metrics patterns |
| **Best Practices**      | Proven development guidelines                |
| **Testing Environment** | n8n demo for integration testing             |
| **AI-Assisted**         | CLAUDE.md guide for AI-powered development   |

## Documentation Index

### Getting Started

| Document                                                  | Purpose                                 | Time   |
| --------------------------------------------------------- | --------------------------------------- | ------ |
| [Getting Started README](getting-started/README.md)       | Quick start for integration development | 5 min  |
| [Environment Setup](getting-started/setup-environment.md) | Detailed environment configuration      | 15 min |
| [n8n Quick Start](examples/n8n-demo/QUICK_START.md)       | Fast n8n demo setup                     | 5 min  |

### n8n Demo

| Document                                                          | Purpose                     | Audience       |
| ----------------------------------------------------------------- | --------------------------- | -------------- |
| [Demo README](examples/n8n-demo/README.md)                        | Complete demo documentation | All users      |
| [Quick Start](examples/n8n-demo/QUICK_START.md)                   | Fastest setup path          | Beginners      |
| [Setup Guide](examples/n8n-demo/SETUP_GUIDE.md)                   | Detailed instructions       | Advanced users |
| [Credentials Guide](examples/n8n-demo/CREDENTIALS_GUIDE.md)       | API key management          | All users      |
| [Credentials Solution](examples/n8n-demo/CREDENTIALS_SOLUTION.md) | Technical deep dive         | Developers     |
| [Demo Workflows](examples/n8n-demo/DEMO_WORKFLOWS.md)             | Workflow details            | All users      |
| [API Reference](examples/n8n-demo/API_REFERENCE.md)               | CLI and API docs            | Developers     |
| [Workflows README](examples/n8n-demo/workflows/README.md)         | Workflow overview           | All users      |

### Development

| Document                                          | Purpose                 | Audience   |
| ------------------------------------------------- | ----------------------- | ---------- |
| [Best Practices](documentation/best-practices.md) | Development guidelines  | Developers |
| [CLAUDE.md](CLAUDE.md)                            | AI-assisted development | All users  |
| [HTTP API Example](examples/http-api/)            | Complete example        | Developers |

## Technology Stack

### n8n Demo Environment

- **n8n** - Workflow automation platform
- **PostgreSQL** - Primary database
- **Redis** - Cache and queue
- **MongoDB** - Document storage
- **Elasticsearch** - Search and analytics
- **Prometheus** - Metrics collection
- **Grafana** - Visualization
- **Docker Compose** - Orchestration

### Datadog Integration

- **Python 3.8+** - Programming language
- **Datadog Agent Check API** - Integration framework
- **pytest** - Testing framework
- **ddev** - Development toolkit

## Common Tasks

### Start n8n Demo

```bash
cd examples/n8n-demo
./setup-demo.sh
```

### Create New Integration

```bash
# Using ddev
ddev create my-integration

# Or using template
cp -r templates/basic-integration my-integration
```

### Test Integration

```bash
# With n8n demo running
ddev test my-integration
```

### View Logs

```bash
cd examples/n8n-demo
docker compose logs -f
```

### Stop Everything

```bash
cd examples/n8n-demo
docker compose down
```

## Support and Resources

### Within Repository

- **[Main README](README.md)** - Start here
- **[Best Practices](documentation/best-practices.md)** - Development guidelines
- **[CLAUDE.md](CLAUDE.md)** - AI assistance guide

### External Resources

#### n8n

- [n8n Documentation](https://docs.n8n.io/)
- [n8n Community](https://community.n8n.io/)
- [n8n GitHub](https://github.com/n8n-io/n8n)

#### Datadog

- [Agent Development Docs](https://docs.datadoghq.com/developers/)
- [Integration Guide](https://docs.datadoghq.com/developers/integrations/)
- [API Reference](https://datadoghq.dev/integrations-core/base/checks/)
- [Community Integrations](https://github.com/DataDog/integrations-extras)

## Contributing

This repository is designed to be a living resource. Contributions welcome!

### Ways to Contribute

1. **Add Examples** - Share your integration examples
2. **Improve Documentation** - Fix typos, add clarity
3. **Create Workflows** - Share n8n workflows
4. **Report Issues** - Help improve the repository
5. **Share Patterns** - Add code snippets and patterns

### Getting Help

1. Review the documentation in this repository
2. Check the [n8n Community](https://community.n8n.io/)
3. Visit [Datadog Developer Docs](https://docs.datadoghq.com/developers/)

## What's Next?

Choose your path:

1. **🚀 Quick Start** → [n8n Demo Quick Start](examples/n8n-demo/QUICK_START.md)
2. **📚 Learn** → [Getting Started Guide](getting-started/README.md)
3. **💻 Build** → [HTTP API Example](examples/http-api/)
4. **🎯 Best Practices** → [Best Practices Guide](documentation/best-practices.md)

---

**Ready to begin?** Start with the [Main README](README.md) or jump to the [n8n Quick Start](examples/n8n-demo/QUICK_START.md)!
