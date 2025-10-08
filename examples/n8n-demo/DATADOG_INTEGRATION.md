# Datadog Integration Guide

This document explains how the Datadog Agent is configured in the n8n demo environment and what data it collects.

**Quick Navigation:** [Main Demo README](README.md) | [Docker Compose](docker-compose.yml) | [Security](../../SECURITY.md) | [Back to Repository](../../README.md)

## Overview

The n8n demo environment includes a fully configured Datadog Agent that automatically collects:

- Container logs from all services
- Application Performance Monitoring (APM) traces
- Infrastructure metrics
- n8n workflow execution metrics via Prometheus
- Custom metrics from workflows

## Configuration

### Required Environment Variables

Set these in your `.env` file:

```bash
# Datadog API Key (required)
DD_API_KEY=your_datadog_api_key_here

# Datadog Site (required, varies by region)
DD_SITE=datadoghq.com  # US1
# DD_SITE=datadoghq.eu  # EU
# DD_SITE=us3.datadoghq.com  # US3
# DD_SITE=us5.datadoghq.com  # US5
# DD_SITE=ap1.datadoghq.com  # AP1
# DD_SITE=ddog-gov.com  # US1-FED
```

### Get Your API Key

1. Log in to your Datadog account
2. Navigate to: **Organization Settings** → **API Keys**
3. Create a new API key or copy an existing one
4. Add it to your `.env` file

## What's Monitored

### 1. Container Logs

The Datadog Agent automatically collects logs from all containers:

**Services monitored:**

- n8n application logs
- PostgreSQL database logs
- Redis cache logs
- MongoDB logs
- Elasticsearch logs
- Prometheus logs
- Grafana logs
- MailHog SMTP logs

**Configuration:**

```yaml
DD_LOGS_ENABLED: true
DD_LOGS_CONFIG_CONTAINER_COLLECT_ALL: true
DD_CONTAINER_EXCLUDE: "image:datadog/agent"
```

**View logs in Datadog:**

- Go to **Logs** → **Live Tail**
- Filter by: `service:n8n-demo`
- Filter by container: `container_name:n8n`

### 2. Application Performance Monitoring (APM)

APM is enabled to trace requests and transactions:

**Configuration:**

```yaml
DD_APM_ENABLED: true
DD_PROFILING_ENABLED: true
DD_RUNTIME_METRICS_ENABLED: true
DD_APM_NON_LOCAL_TRAFFIC: true
```

**What's traced:**

- n8n workflow executions
- Database queries
- API calls
- Redis operations

**View traces in Datadog:**

- Go to **APM** → **Traces**
- Filter by: `env:docker`
- Service map shows dependencies

### 3. Infrastructure Metrics

The Agent collects system and container metrics:

**Metrics collected:**

- CPU usage per container
- Memory usage and limits
- Disk I/O
- Network traffic
- Container health status

**View metrics in Datadog:**

- Go to **Infrastructure** → **Containers**
- Filter by: `docker_image:n8nio/n8n`

### 4. n8n Workflow Metrics (via Prometheus)

The Agent uses Autodiscovery to scrape Prometheus metrics from n8n:

**Prometheus Configuration:**

```yaml
labels:
  com.datadoghq.ad.check_names: '["openmetrics"]'
  com.datadoghq.ad.init_configs: "[{}]"
  com.datadoghq.ad.instances: |
    [
      {
        "openmetrics_endpoint": "http://%%host%%:%%port%%/metrics",
        "namespace": "n8n",
        "metrics": [
          {"n8n_workflow_executions": "n8n_workflow_executions"}
        ]
      }
    ]
```

**Workflow metrics available:**

- `n8n.workflow_executions` - Total workflow executions
- `n8n.workflow_execution_duration` - Execution duration
- `n8n.workflow_execution_status` - Success/failure status
- `n8n.active_workflows` - Number of active workflows

**View workflow metrics in Datadog:**

- Go to **Metrics** → **Explorer**
- Search for: `n8n.*`
- Create dashboards and monitors

### 5. Custom Metrics from Workflows

n8n workflows can send custom metrics to Datadog using the Datadog StatsD node or HTTP API.

**Example: Send custom metric from workflow**

```json
{
  "metric": "n8n.custom.order_count",
  "type": "count",
  "value": 1,
  "tags": ["workflow:order_processing", "env:demo"]
}
```

## Agent Configuration Details

### Volume Mounts

The Agent has access to:

```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock:ro # Docker API
  - /var/lib/docker/containers:/var/lib/docker/containers:ro # Container logs
  - /proc/:/host/proc/:ro # Process info
  - /sys/fs/cgroup/:/host/sys/fs/cgroup:ro # cgroup stats
  - /etc/os-release:/host/etc/os-release:ro # OS info
```

### Network Configuration

Custom DNS for reliability:

```yaml
dns:
  - 8.8.8.8 # Google DNS
  - 8.8.4.4 # Google DNS backup
```

### Health Check

The Agent includes a health check:

```yaml
healthcheck:
  test: ["CMD", "agent", "health"]
  interval: 30s
  timeout: 10s
  retries: 3
```

Check Agent health:

```bash
docker compose exec datadog-agent agent health
```

## Datadog Dashboards

### Pre-built Dashboards

Once data flows in, you can use these Datadog dashboards:

1. **Container Overview**

   - Go to **Dashboards** → **Dashboard List**
   - Search for "Docker"
   - View container metrics

2. **n8n Workflow Performance**

   - Create custom dashboard
   - Add workflow execution metrics
   - Monitor success rates

3. **Database Performance**
   - PostgreSQL integration dashboard
   - Query performance
   - Connection pool stats

### Creating Custom Dashboard

```bash
# Example dashboard JSON
{
  "title": "n8n Demo Environment",
  "widgets": [
    {
      "definition": {
        "type": "timeseries",
        "requests": [
          {
            "q": "avg:n8n.workflow_executions{*}",
            "display_type": "line"
          }
        ],
        "title": "Workflow Executions"
      }
    }
  ]
}
```

## Monitors and Alerts

### Recommended Monitors

1. **Workflow Failure Rate**

```
avg(last_5m):
  sum:n8n.workflow_executions{status:failed} /
  sum:n8n.workflow_executions{*} > 0.1
```

Alert when >10% of workflows fail

2. **Container Resource Usage**

```
avg(last_5m):
  avg:docker.mem.rss{container_name:n8n} > 2147483648
```

Alert when n8n uses >2GB memory

3. **Database Connection Pool**

```
avg(last_5m):
  avg:postgresql.connections{*} > 80
```

Alert when PostgreSQL connections >80

4. **n8n Service Availability**

```
avg(last_5m):
  avg:docker.container.health{container_name:n8n} < 1
```

Alert when n8n container is unhealthy

## Troubleshooting

### Agent Not Starting

Check Agent logs:

```bash
docker compose logs datadog-agent
```

Common issues:

1. **Invalid API Key**

   ```
   Error: API key is invalid
   ```

   **Fix:** Verify `DD_API_KEY` in `.env`

2. **Wrong Site**

   ```
   Error: Could not reach Datadog intake
   ```

   **Fix:** Set correct `DD_SITE` (e.g., `datadoghq.eu`)

3. **Permission Issues**
   ```
   Error: Cannot access /var/run/docker.sock
   ```
   **Fix:** Ensure Docker socket is accessible

### No Logs Appearing

Check log configuration:

```bash
docker compose exec datadog-agent agent status
```

Verify:

- `DD_LOGS_ENABLED: true`
- Containers are running
- Log processing is enabled in Datadog

### No Metrics from Prometheus

Check Autodiscovery:

```bash
docker compose exec datadog-agent agent status | grep -A 10 "openmetrics"
```

Verify:

- Prometheus labels are set on n8n container
- Prometheus is running: `curl http://localhost:9090/metrics`
- n8n metrics are exposed

### Agent Status

View complete Agent status:

```bash
# Full status
docker compose exec datadog-agent agent status

# Check specific integrations
docker compose exec datadog-agent agent status | grep -A 5 "docker"
docker compose exec datadog-agent agent status | grep -A 5 "openmetrics"

# Check log collection
docker compose exec datadog-agent agent status | grep -A 10 "Logs Agent"
```

## Performance Impact

### Resource Usage

The Datadog Agent typically uses:

- **CPU:** 1-2% average
- **Memory:** 100-200MB
- **Network:** Minimal (<1MB/min for typical setup)

### Reducing Overhead

1. **Limit Log Collection**

```yaml
DD_LOGS_CONFIG_CONTAINER_COLLECT_ALL: false
DD_CONTAINER_INCLUDE: "name:n8n"
```

2. **Reduce Check Intervals**

```yaml
DD_CONTAINER_CHECK_INTERVAL: 60 # Check every 60s instead of 10s
```

3. **Disable Unused Features**

```yaml
DD_APM_ENABLED: false # Disable APM if not needed
DD_PROCESS_AGENT_ENABLED: false # Disable process monitoring
```

## Integration with n8n Check

The parent repository includes a Datadog integration for n8n:

- **Check Code:** `../../datadog_checks/n8n/check.py`
- **Configuration:** `../../datadog_checks/n8n/data/conf.yaml.example`
- **Manifest:** `../../manifest.json`

This custom integration extends the Agent with n8n-specific monitoring:

- Workflow execution tracking
- API health checks
- Custom metric collection
- Event creation

## Security Best Practices

1. **Protect API Key**

   - Never commit `.env` with real API key
   - Use separate keys for dev/staging/prod
   - Rotate keys regularly

2. **Limit Agent Permissions**

   - Agent runs with Docker socket access (required)
   - Consider using read-only Docker socket if possible
   - Review volume mounts

3. **Network Security**
   - Agent communicates with Datadog over HTTPS
   - No inbound connections required
   - Consider using a proxy if needed

## Related Documentation

- [Main Demo README](README.md) - Complete demo documentation
- [Docker Compose](docker-compose.yml) - Service configuration
- [Security Best Practices](../../SECURITY.md) - Security guidelines
- [Datadog Documentation](https://docs.datadoghq.com/) - Official Datadog docs
- [Agent Configuration](https://docs.datadoghq.com/agent/docker/) - Docker Agent docs

---

**Need help?** Open an issue in the repository or check the Datadog support documentation.
