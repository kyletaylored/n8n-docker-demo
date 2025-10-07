# Documentation Navigation Guide

This document provides a complete map of all documentation in the repository with descriptions and recommended reading order.

## Quick Start Paths

### Path 1: I Want to Run the n8n Demo (5 minutes)

1. [Quick Start Guide](examples/n8n-demo/QUICK_START.md) - Fastest way to get running
2. [Main Demo README](examples/n8n-demo/README.md) - Complete demo documentation
3. [Demo Workflows](examples/n8n-demo/DEMO_WORKFLOWS.md) - Understanding what's running

### Path 2: I Want to Build a Datadog Integration (30 minutes)

1. [Getting Started](getting-started/README.md) - Integration development basics
2. [HTTP API Example](examples/http-api/) - Working integration code
3. [Best Practices](documentation/best-practices.md) - Development guidelines
4. [n8n Demo](examples/n8n-demo/README.md) - Test environment

### Path 3: I Want to Understand Everything (2 hours)

1. [Main README](README.md) - Repository overview
2. [Repository Overview](REPOSITORY_OVERVIEW.md) - Detailed structure
3. [Getting Started](getting-started/README.md) - Development basics
4. [n8n Demo Setup Guide](examples/n8n-demo/SETUP_GUIDE.md) - Detailed setup
5. [Best Practices](documentation/best-practices.md) - Guidelines
6. [Security](SECURITY.md) - Security best practices

## Complete Documentation Map

### Root Level Documentation

| Document                                         | Purpose                                  | Audience   | Time   |
| ------------------------------------------------ | ---------------------------------------- | ---------- | ------ |
| [README.md](README.md)                           | Main repository overview and quick start | Everyone   | 10 min |
| [REPOSITORY_OVERVIEW.md](REPOSITORY_OVERVIEW.md) | Detailed structure and navigation        | Everyone   | 15 min |
| [CLAUDE.md](CLAUDE.md)                           | AI-assisted development guide            | Developers | 20 min |
| [SECURITY.md](SECURITY.md)                       | Security best practices                  | Everyone   | 30 min |
| [NAVIGATION.md](NAVIGATION.md)                   | This document                            | Everyone   | 5 min  |
| [.gitignore](.gitignore)                         | Git ignore rules                         | Developers | 2 min  |

### Getting Started

| Document                                                                     | Purpose                                 | Audience   | Time   |
| ---------------------------------------------------------------------------- | --------------------------------------- | ---------- | ------ |
| [getting-started/README.md](getting-started/README.md)                       | Quick start for integration development | Developers | 15 min |
| [getting-started/setup-environment.md](getting-started/setup-environment.md) | Detailed environment setup              | Developers | 20 min |

### n8n Demo Environment

#### Main Documentation

| Document                                                             | Purpose                     | Audience  | Time   |
| -------------------------------------------------------------------- | --------------------------- | --------- | ------ |
| [examples/n8n-demo/README.md](examples/n8n-demo/README.md)           | Complete demo documentation | Everyone  | 15 min |
| [examples/n8n-demo/QUICK_START.md](examples/n8n-demo/QUICK_START.md) | 5-minute setup guide        | Beginners | 5 min  |
| [examples/n8n-demo/SETUP_GUIDE.md](examples/n8n-demo/SETUP_GUIDE.md) | Detailed setup instructions | Advanced  | 30 min |

#### Credentials

| Document                                                                               | Purpose                              | Audience   | Time   |
| -------------------------------------------------------------------------------------- | ------------------------------------ | ---------- | ------ |
| [examples/n8n-demo/CREDENTIALS_GUIDE.md](examples/n8n-demo/CREDENTIALS_GUIDE.md)       | User guide for credential management | Everyone   | 20 min |
| [examples/n8n-demo/CREDENTIALS_SOLUTION.md](examples/n8n-demo/CREDENTIALS_SOLUTION.md) | Technical implementation details     | Developers | 30 min |

#### Workflows

| Document                                                                       | Purpose                         | Audience | Time   |
| ------------------------------------------------------------------------------ | ------------------------------- | -------- | ------ |
| [examples/n8n-demo/DEMO_WORKFLOWS.md](examples/n8n-demo/DEMO_WORKFLOWS.md)     | Detailed workflow documentation | Everyone | 25 min |
| [examples/n8n-demo/workflows/README.md](examples/n8n-demo/workflows/README.md) | Workflow directory overview     | Everyone | 10 min |

#### Reference

| Document                                                                 | Purpose                   | Audience   | Time   |
| ------------------------------------------------------------------------ | ------------------------- | ---------- | ------ |
| [examples/n8n-demo/API_REFERENCE.md](examples/n8n-demo/API_REFERENCE.md) | n8n CLI and API reference | Developers | 15 min |

#### Configuration Files

| File                                                                         | Purpose                        | Audience   |
| ---------------------------------------------------------------------------- | ------------------------------ | ---------- |
| [examples/n8n-demo/env.example](examples/n8n-demo/env.example)               | Environment variables template | Everyone   |
| [examples/n8n-demo/docker-compose.yml](examples/n8n-demo/docker-compose.yml) | Service orchestration          | Developers |
| [examples/n8n-demo/prometheus.yml](examples/n8n-demo/prometheus.yml)         | Prometheus configuration       | Developers |

#### Scripts

| Script                                                                                                               | Purpose                | Audience   |
| -------------------------------------------------------------------------------------------------------------------- | ---------------------- | ---------- |
| [examples/n8n-demo/setup-demo.sh](examples/n8n-demo/setup-demo.sh)                                                   | Automated setup        | Everyone   |
| [examples/n8n-demo/scripts/create-credentials-from-env.sh](examples/n8n-demo/scripts/create-credentials-from-env.sh) | Credential creation    | Advanced   |
| [examples/n8n-demo/scripts/manual-import.sh](examples/n8n-demo/scripts/manual-import.sh)                             | Manual workflow import | Advanced   |
| [examples/n8n-demo/scripts/api-setup.sh](examples/n8n-demo/scripts/api-setup.sh)                                     | API-based setup        | Advanced   |
| [examples/n8n-demo/scripts/create-database-tables.sql](examples/n8n-demo/scripts/create-database-tables.sql)         | Database schema        | Developers |

### Examples

| Example                                  | Purpose                      | Audience   | Time   |
| ---------------------------------------- | ---------------------------- | ---------- | ------ |
| [examples/http-api/](examples/http-api/) | HTTP API integration example | Developers | 20 min |

### Templates

| Template                                                     | Purpose                    | Audience   | Time   |
| ------------------------------------------------------------ | -------------------------- | ---------- | ------ |
| [templates/basic-integration/](templates/basic-integration/) | Basic integration template | Developers | 15 min |

### Documentation

| Document                                                               | Purpose                      | Audience   | Time      |
| ---------------------------------------------------------------------- | ---------------------------- | ---------- | --------- |
| [documentation/best-practices.md](documentation/best-practices.md)     | Development best practices   | Developers | 30 min    |
| [documentation/n8n-public-api.json](documentation/n8n-public-api.json) | n8n API specification (JSON) | Developers | Reference |
| [documentation/n8n-public-api.yaml](documentation/n8n-public-api.yaml) | n8n API specification (YAML) | Developers | Reference |

### Code Snippets

| Snippet                                                                                        | Purpose                      | Audience   |
| ---------------------------------------------------------------------------------------------- | ---------------------------- | ---------- |
| [code-snippets/error-handling/http_requests.py](code-snippets/error-handling/http_requests.py) | HTTP error handling patterns | Developers |
| [code-snippets/metrics-collection/patterns.py](code-snippets/metrics-collection/patterns.py)   | Metrics collection patterns  | Developers |

### Tools

| Tool                                                                                                 | Purpose                | Audience   |
| ---------------------------------------------------------------------------------------------------- | ---------------------- | ---------- |
| [tools/validation-scripts/validate_integration.py](tools/validation-scripts/validate_integration.py) | Integration validation | Developers |

## Documentation by Topic

### Security

1. [SECURITY.md](SECURITY.md) - Main security guide
2. [.gitignore](.gitignore) - Preventing credential leaks
3. [Credentials Guide](examples/n8n-demo/CREDENTIALS_GUIDE.md) - Credential management
4. [env.example](examples/n8n-demo/env.example) - Environment variable template

### Setup and Installation

1. [Quick Start](examples/n8n-demo/QUICK_START.md) - Fastest setup
2. [Setup Guide](examples/n8n-demo/SETUP_GUIDE.md) - Detailed setup
3. [Getting Started](getting-started/README.md) - Integration development setup
4. [Environment Setup](getting-started/setup-environment.md) - Development environment

### Development

1. [Best Practices](documentation/best-practices.md) - Development guidelines
2. [CLAUDE.md](CLAUDE.md) - AI-assisted development
3. [HTTP API Example](examples/http-api/) - Working example
4. [Basic Template](templates/basic-integration/) - Starter template
5. [Code Snippets](code-snippets/) - Reusable patterns

### n8n Workflows

1. [Demo Workflows Guide](examples/n8n-demo/DEMO_WORKFLOWS.md) - Detailed workflow docs
2. [Workflows README](examples/n8n-demo/workflows/README.md) - Workflow overview
3. [Workflow Files](examples/n8n-demo/workflows/) - JSON workflow definitions

### API and CLI Reference

1. [API Reference](examples/n8n-demo/API_REFERENCE.md) - n8n CLI and API
2. [n8n API Spec (JSON)](documentation/n8n-public-api.json) - OpenAPI specification
3. [n8n API Spec (YAML)](documentation/n8n-public-api.yaml) - OpenAPI specification

### Troubleshooting

1. [Quick Start Troubleshooting](examples/n8n-demo/QUICK_START.md#troubleshooting)
2. [Setup Guide Troubleshooting](examples/n8n-demo/SETUP_GUIDE.md#troubleshooting)
3. [Main README Troubleshooting](README.md#troubleshooting)
4. [Credentials Guide Troubleshooting](examples/n8n-demo/CREDENTIALS_GUIDE.md#troubleshooting)

## Recommended Reading Order by Role

### Beginner (Just Want to Try n8n)

1. [Quick Start](examples/n8n-demo/QUICK_START.md)
2. [Demo Workflows](examples/n8n-demo/DEMO_WORKFLOWS.md)
3. [Credentials Guide](examples/n8n-demo/CREDENTIALS_GUIDE.md)

### Developer (Building Integrations)

1. [Main README](README.md)
2. [Getting Started](getting-started/README.md)
3. [HTTP API Example](examples/http-api/)
4. [Best Practices](documentation/best-practices.md)
5. [n8n Demo](examples/n8n-demo/README.md)
6. [Security](SECURITY.md)

### Advanced User (Deep Dive)

1. [Repository Overview](REPOSITORY_OVERVIEW.md)
2. [Setup Guide](examples/n8n-demo/SETUP_GUIDE.md)
3. [Credentials Solution](examples/n8n-demo/CREDENTIALS_SOLUTION.md)
4. [API Reference](examples/n8n-demo/API_REFERENCE.md)
5. [CLAUDE.md](CLAUDE.md)
6. [Security](SECURITY.md)

### DevOps/SRE (Deployment Focus)

1. [Setup Guide](examples/n8n-demo/SETUP_GUIDE.md)
2. [Security](SECURITY.md)
3. [docker-compose.yml](examples/n8n-demo/docker-compose.yml)
4. [Credentials Solution](examples/n8n-demo/CREDENTIALS_SOLUTION.md)
5. [Scripts](examples/n8n-demo/scripts/)

## External Links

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

## Contributing to Documentation

When adding new documentation:

1. Add it to the appropriate section in this navigation guide
2. Add cross-links to related documents
3. Include a "Quick Navigation" section at the top
4. Update the main README if it's a major addition
5. Follow the existing documentation style

## Getting Help

If you can't find what you're looking for:

1. Check this navigation guide first
2. Use GitHub's search feature
3. Review the [Repository Overview](REPOSITORY_OVERVIEW.md)
4. Check external resources listed above
5. Open an issue if documentation is missing

## Documentation Standards

All documentation in this repository follows these standards:

- **Quick Navigation** - Links at the top of each document
- **Clear Purpose** - First paragraph explains what the document covers
- **Audience Indication** - Who should read this document
- **Time Estimates** - How long it takes to read/complete
- **Cross-Links** - Links to related documents
- **Examples** - Code examples where applicable
- **Troubleshooting** - Common issues and solutions

---

**Last Updated:** This navigation guide is maintained alongside the repository documentation.
