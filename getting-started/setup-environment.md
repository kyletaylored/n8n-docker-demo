# Environment Setup for Datadog Integration Development

This guide provides detailed instructions for setting up your development environment.

## System Requirements

- **Operating System**: Linux, macOS, or Windows
- **Python**: 3.8 or higher
- **Memory**: 4GB RAM minimum, 8GB recommended
- **Disk Space**: 2GB free space

## Installation Steps

### 1. Install Python

#### macOS (using Homebrew)

```bash
# Install Homebrew if not already installed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Python
brew install python@3.9

# Verify installation
python3 --version
```

#### Ubuntu/Debian

```bash
# Update package list
sudo apt update

# Install Python and pip
sudo apt install python3 python3-pip python3-venv

# Verify installation
python3 --version
```

#### Windows

1. Download Python from [python.org](https://www.python.org/downloads/)
2. Run installer with "Add Python to PATH" checked
3. Verify installation: `python --version`

### 2. Install Git

#### macOS

```bash
brew install git
```

#### Ubuntu/Debian

```bash
sudo apt install git
```

#### Windows

Download from [git-scm.com](https://git-scm.com/download/win)

### 3. Install ddev (Datadog Development Toolkit)

```bash
# Install ddev
pip install ddev

# Verify installation
ddev --version

# Configure ddev for extras repository
ddev config set repo extras
```

### 4. Clone Repository

```bash
# Clone integrations-extras repository
git clone https://github.com/DataDog/integrations-extras.git
cd integrations-extras

# Set up ddev environment
ddev env set extras
```

### 5. Install Dependencies

```bash
# Install base dependencies
pip install -e .

# Install development dependencies
pip install -e ".[deps]"
```

## IDE Setup

### Visual Studio Code

1. Install Python extension
2. Install Python linter (pylint or flake8)
3. Configure Python interpreter

#### Recommended Extensions

```json
{
  "recommendations": [
    "ms-python.python",
    "ms-python.pylint",
    "ms-python.flake8",
    "ms-python.black-formatter"
  ]
}
```

#### Settings

```json
{
  "python.defaultInterpreterPath": "./venv/bin/python",
  "python.linting.enabled": true,
  "python.linting.pylintEnabled": true,
  "python.formatting.provider": "black"
}
```

### PyCharm

1. Open project in PyCharm
2. Configure Python interpreter
3. Enable code inspection
4. Set up run configurations

## Virtual Environment (Recommended)

```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
# On macOS/Linux:
source venv/bin/activate

# On Windows:
venv\Scripts\activate

# Install dependencies in virtual environment
pip install ddev
pip install -e .
```

## Configuration

### 1. ddev Configuration

```bash
# Set repository type
ddev config set repo extras

# Set environment
ddev env set extras

# Verify configuration
ddev config show
```

### 2. Git Configuration

```bash
# Set up git user
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Set up git hooks (optional)
ddev config set hooks true
```

### 3. Agent Configuration

For local testing, you'll need a Datadog agent:

```bash
# Install agent (macOS with Homebrew)
brew install datadog-agent

# Or download from Datadog website
# https://app.datadoghq.com/account/settings/agent/latest
```

## Validation

### 1. Test ddev Installation

```bash
# Check ddev is working
ddev --help

# Test repository configuration
ddev config show
```

### 2. Test Integration Creation

```bash
# Create test integration
ddev create test-integration

# Run basic tests
ddev test test-integration

# Clean up test integration
rm -rf test-integration
```

### 3. Test Agent Integration

```bash
# Start agent
sudo datadog-agent start

# Check agent status
datadog-agent status

# Test with sample integration
ddev env start test-integration
```

## Troubleshooting

### Common Issues

#### ddev Command Not Found

```bash
# Add Python bin directory to PATH
export PATH="$HOME/.local/bin:$PATH"

# Or reinstall with --user flag
pip install --user ddev
```

#### Permission Errors

```bash
# Fix pip permissions
pip install --user ddev

# Or use virtual environment
python3 -m venv venv
source venv/bin/activate
pip install ddev
```

#### Agent Connection Issues

```bash
# Check agent configuration
datadog-agent configcheck

# Check agent logs
tail -f /var/log/datadog/agent.log

# Restart agent
sudo datadog-agent restart
```

### Environment Variables

Set these environment variables for development:

```bash
# Add to ~/.bashrc or ~/.zshrc
export DD_API_KEY="your-api-key"
export DD_SITE="datadoghq.com"  # or datadoghq.eu for EU
export DD_LOGS_ENABLED=true
export DD_LOGS_CONFIG_CONTAINER_COLLECT_ALL=true
```

## Next Steps

- [First Integration Guide](first-integration.md)
- [Examples](../examples/)
- [Templates](../templates/)
- [Best Practices](../documentation/best-practices.md)
