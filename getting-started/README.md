# Getting Started with Datadog Integration Development

This guide will walk you through creating your first Datadog agent-based integration. This repository includes templates, examples, and a complete n8n demo environment for testing your integrations.

**Quick Navigation:** [Main README](../README.md) | [n8n Demo](../examples/n8n-demo/README.md) | [Best Practices](../documentation/best-practices.md) | [HTTP API Example](../examples/http-api/) | [Templates](../templates/)

## Prerequisites

- Python 3.8+
- Git
- Docker and Docker Compose (for n8n demo environment)
- Basic understanding of Python
- Access to a Datadog account (for testing)

## Two Paths to Get Started

### Path 1: Start with n8n Demo (Recommended)

Get hands-on experience with a real service to monitor:

```bash
# Navigate to the n8n demo
cd ../examples/n8n-demo

# Run the automated setup
chmod +x setup-demo.sh
./setup-demo.sh
```

This gives you a running n8n instance with workflows generating data - perfect for building and testing a Datadog integration!

📖 **See:** [n8n Demo Quick Start](../examples/n8n-demo/QUICK_START.md)

### Path 2: Start with Integration Development

Jump straight into building a Datadog integration:

## Quick Start (5 minutes)

### 1. Install Development Tools

```bash
# Install ddev (Datadog development toolkit)
pip install ddev

# Verify installation
ddev --version
```

### 2. Create Your First Integration

```bash
# Navigate to your integrations-extras directory
cd /path/to/integrations-extras

# Create a new integration
ddev create my-integration

# This will create the basic structure and prompt for configuration
```

### 3. Basic Integration Structure

After running `ddev create`, you'll have:

```
my-integration/
├── datadog_checks/
│   └── my_integration/
│       ├── __init__.py
│       ├── __about__.py
│       ├── check.py
│       └── data/
│           └── conf.yaml.example
├── tests/
│   ├── __init__.py
│   └── test_unit.py
├── manifest.json
├── README.md
└── pyproject.toml
```

### 4. Implement Basic Check

Edit `datadog_checks/my_integration/check.py`:

```python
from datadog_checks.base import AgentCheck

class MyIntegrationCheck(AgentCheck):
    __NAMESPACE__ = 'my_integration'

    def check(self, _):
        # Submit a simple metric
        self.gauge('test.metric', 1.0, tags=['integration:my_integration'])

        # Submit a service check
        self.service_check('my_integration.can_connect', AgentCheck.OK)
```

### 5. Test Your Integration

```bash
# Run tests
ddev test my-integration

# Test with local agent
ddev env start my-integration

# Check agent status
datadog-agent status
```

### 6. View Your Metrics

1. Go to your Datadog dashboard
2. Navigate to Metrics Explorer
3. Search for `my_integration.test.metric`

## Next Steps

### Build a Real Integration

Now that you understand the basics, try building an integration for the n8n demo:

1. **Monitor n8n Workflows** - Track execution counts, success/failure rates
2. **Database Metrics** - Monitor PostgreSQL, Redis, MongoDB performance
3. **API Performance** - Track external API response times
4. **Resource Usage** - Monitor CPU, memory, disk usage

See [CLAUDE.md](../CLAUDE.md) for guidance on building an n8n integration.

### Learn More

- [Environment Setup](setup-environment.md) - Detailed environment configuration
- [HTTP API Example](../examples/http-api/) - Complete HTTP API integration example
- [n8n Demo](../examples/n8n-demo/) - Full demo environment with monitoring
- [Templates](../templates/) - Reusable code templates
- [Best Practices](../documentation/best-practices.md) - Development guidelines

## Common Issues

### Integration Not Appearing

- Check agent logs: `datadog-agent check my-integration`
- Verify configuration file is in correct location
- Ensure integration is properly installed

### Metrics Not Showing

- Check metric namespace matches `__NAMESPACE__`
- Verify tags are properly formatted
- Check Datadog agent status

### Build Errors

- Ensure all dependencies are installed
- Check Python version compatibility
- Verify file permissions

## Getting Help

### Within This Repository

- **[Best Practices](../documentation/best-practices.md)** - Development guidelines and patterns
- **[HTTP API Example](../examples/http-api/)** - Complete working example
- **[n8n Demo](../examples/n8n-demo/)** - Test environment with real data
- **[CLAUDE.md](../CLAUDE.md)** - AI-assisted development guide

### External Resources

- [Datadog Agent Development Docs](https://docs.datadoghq.com/developers/)
- [Integration Development Guide](https://docs.datadoghq.com/developers/integrations/)
- [Agent Check API Reference](https://datadoghq.dev/integrations-core/base/checks/)
- [Community Integrations](https://github.com/DataDog/integrations-extras)

## Testing Your Integration

### With n8n Demo Environment

The n8n demo provides a perfect testing ground:

```bash
# Start the n8n demo
cd ../examples/n8n-demo
./setup-demo.sh

# Your integration can now collect metrics from:
# - n8n API: http://localhost:5678/api/v1
# - PostgreSQL: localhost:5432
# - Redis: localhost:6379
# - MongoDB: localhost:27017
# - Prometheus: http://localhost:9090
# - Grafana: http://localhost:3000
```

### Running Integration Tests

```bash
# Test your integration against n8n
ddev test my-integration

# Check integration with local agent
ddev env start my-integration

# Verify metrics are being collected
datadog-agent check my-integration
```

## What's Next?

1. **Explore the n8n demo** - See [Quick Start](../examples/n8n-demo/QUICK_START.md)
2. **Review the HTTP API example** - See [examples/http-api](../examples/http-api/)
3. **Build your integration** - Use templates and examples
4. **Test with real data** - Use the n8n demo environment
5. **Follow best practices** - See [documentation/best-practices.md](../documentation/best-practices.md)
6. **Contribute back** - Share your integration with the community
