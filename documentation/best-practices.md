# Datadog Integration Development Best Practices

This document outlines best practices for developing Datadog agent-based integrations.

## Code Organization

### 1. Class Structure

```python
class IntegrationCheck(AgentCheck):
    __NAMESPACE__ = 'integration_name'

    def __init__(self, name, init_config, instances):
        super().__init__(name, init_config, instances)
        # Initialize configuration
        self._setup_config()
        self._setup_http_client()
        self._setup_authentication()

    def check(self, _):
        """Main check method - keep this focused and readable."""
        try:
            self.collect_metrics()
            self.collect_health_checks()
            self.service_check('integration.can_connect', AgentCheck.OK)
        except Exception as e:
            self.log.error("Check failed: %s", str(e))
            self.service_check('integration.can_connect', AgentCheck.CRITICAL)

    def collect_metrics(self):
        """Collect and submit metrics."""
        pass

    def collect_health_checks(self):
        """Perform health checks."""
        pass
```

### 2. Method Naming

- Use descriptive method names: `collect_api_metrics()` not `get_data()`
- Use verbs for actions: `validate_config()`, `process_response()`
- Use nouns for properties: `get_common_tags()`, `get_auth_headers()`

### 3. Error Handling

```python
def collect_metrics(self):
    """Collect metrics with proper error handling."""
    try:
        response = self.http.get(self.url)
        response.raise_for_status()
        data = response.json()
        self._process_metrics(data)
    except ConnectionError as e:
        self.log.error("Connection failed: %s", str(e))
        self.service_check('integration.can_connect', AgentCheck.CRITICAL)
    except HTTPError as e:
        self.log.error("HTTP error: %s", str(e))
        self.service_check('integration.can_connect', AgentCheck.CRITICAL)
    except Exception as e:
        self.log.error("Unexpected error: %s", str(e))
        raise
```

## Configuration Management

### 1. Configuration Validation

```python
def _validate_config(self):
    """Validate configuration parameters."""
    required_params = ['url']
    for param in required_params:
        if not self.instance.get(param):
            raise ValueError(f"Required parameter '{param}' is missing")

    # Validate URL format
    url = self.instance.get('url')
    if not url.startswith(('http://', 'https://')):
        raise ValueError("URL must start with http:// or https://")

    # Validate timeout
    timeout = self.instance.get('timeout', 10)
    if not isinstance(timeout, (int, float)) or timeout <= 0:
        raise ValueError("Timeout must be a positive number")
```

### 2. Default Values

```python
def _setup_config(self):
    """Setup configuration with sensible defaults."""
    self.url = self.instance.get('url')
    self.timeout = self.instance.get('timeout', 10)
    self.retry_count = self.instance.get('retry_count', 3)
    self.tags = self.instance.get('tags', [])
    self.service = self.instance.get('service', 'integration')
```

### 3. Configuration Documentation

Always document configuration parameters in `conf.yaml.example`:

```yaml
## @param url - string - required
## The URL of your service to monitor.
##
## Example: https://api.example.com
#
url: <URL>
## @param timeout - integer - optional - default: 10
## Request timeout in seconds.
#
# timeout: 10
```

## Metrics Collection

### 1. Metric Naming

- Use consistent naming conventions
- Use dots to separate hierarchy: `app.requests.total`
- Use descriptive names: `response_time` not `rt`
- Avoid abbreviations when possible

### 2. Metric Types

```python
# Gauge - current value
self.gauge('memory.usage', 75.5, tags=['component:cache'])

# Counter - cumulative value
self.monotonic_count('requests.total', 1000, tags=['method:GET'])

# Rate - per-second rate
self.rate('requests.rate', 10.5, tags=['endpoint:api'])

# Histogram - distribution
self.histogram('response_time', 0.25, tags=['endpoint:api'])
```

### 3. Tagging Strategy

```python
def get_common_tags(self):
    """Get common tags for all metrics."""
    tags = self.tags.copy()
    tags.append(f'url:{self.url}')
    tags.append(f'service:{self.service}')
    return tags

def submit_metric_with_tags(self, name, value, additional_tags=None):
    """Submit metric with proper tagging."""
    tags = self.get_common_tags()
    if additional_tags:
        tags.extend(additional_tags)
    self.gauge(name, value, tags=tags)
```

## Error Handling

### 1. Exception Hierarchy

```python
try:
    response = self.http.get(self.url)
    response.raise_for_status()
except ConnectionError:
    # Network issues - retry
    self.log.error("Connection failed")
    self.service_check('integration.can_connect', AgentCheck.CRITICAL)
except HTTPError as e:
    # HTTP errors - don't retry
    self.log.error("HTTP error: %s", str(e))
    self.service_check('integration.can_connect', AgentCheck.CRITICAL)
except Timeout:
    # Timeout - retry
    self.log.error("Request timeout")
    self.service_check('integration.can_connect', AgentCheck.CRITICAL)
except Exception as e:
    # Unexpected errors
    self.log.error("Unexpected error: %s", str(e))
    raise
```

### 2. Circuit Breaker Pattern

```python
def __init__(self, name, init_config, instances):
    super().__init__(name, init_config, instances)
    self.failure_count = 0
    self.circuit_open = False
    self.last_failure_time = 0
    self.circuit_breaker_threshold = 5
    self.circuit_breaker_timeout = 60

def _is_circuit_open(self):
    """Check if circuit breaker is open."""
    if not self.circuit_open:
        return False

    if time.time() - self.last_failure_time > self.circuit_breaker_timeout:
        self.circuit_open = False
        self.failure_count = 0
        return False

    return True
```

### 3. Retry Logic

```python
def make_request_with_retry(self, url, max_retries=3, backoff_factor=1):
    """Make HTTP request with exponential backoff."""
    for attempt in range(max_retries + 1):
        try:
            response = self.http.get(url)
            response.raise_for_status()
            return response
        except (ConnectionError, Timeout) as e:
            if attempt < max_retries:
                delay = backoff_factor * (2 ** attempt)
                self.log.warning("Request failed, retrying in %ds: %s", delay, str(e))
                time.sleep(delay)
                continue
            else:
                raise
```

## Testing

### 1. Unit Tests

```python
def test_check_initialization(self):
    """Test check initialization."""
    instance = {'url': 'https://api.example.com'}
    check = IntegrationCheck('integration', {}, [instance])
    assert check.url == 'https://api.example.com'

def test_metric_collection(self):
    """Test metric collection."""
    instance = {'url': 'https://api.example.com'}
    check = IntegrationCheck('integration', {}, [instance])

    with patch('requests.get') as mock_get:
        mock_get.return_value.json.return_value = {'metric': 123}
        check.collect_metrics()
        check.gauge.assert_called()
```

### 2. Integration Tests

```python
def test_integration_with_real_service(self):
    """Test with actual service."""
    instance = {'url': 'https://api.example.com'}
    check = IntegrationCheck('integration', {}, [instance])

    # This should not raise exceptions
    check.check({})
```

### 3. Mocking

```python
@patch('requests.get')
def test_http_request(self, mock_get):
    """Test HTTP request handling."""
    mock_response = MagicMock()
    mock_response.json.return_value = {'data': 'test'}
    mock_get.return_value = mock_response

    check = IntegrationCheck('integration', {}, [{'url': 'https://api.example.com'}])
    result = check.make_request('/api/data')

    assert result == {'data': 'test'}
    mock_get.assert_called_once_with('https://api.example.com/api/data')
```

## Performance

### 1. Connection Pooling

```python
def __init__(self, name, init_config, instances):
    super().__init__(name, init_config, instances)
    # HTTP client is automatically pooled
    self.http.options['timeout'] = self.timeout
```

### 2. Caching

```python
def get_cached_data(self, key, fetch_func, ttl=300):
    """Get data from cache or fetch if expired."""
    cached_data = self.read_persistent_cache(key)
    cached_time = self.read_persistent_cache(f"{key}_timestamp")

    if cached_data and cached_time:
        if time.time() - cached_time < ttl:
            return cached_data

    fresh_data = fetch_func()
    self.write_persistent_cache(key, fresh_data)
    self.write_persistent_cache(f"{key}_timestamp", time.time())
    return fresh_data
```

### 3. Async Operations

```python
def collect_metrics_async(self):
    """Collect metrics asynchronously."""
    import asyncio
    import aiohttp

    async def fetch_metrics():
        async with aiohttp.ClientSession() as session:
            async with session.get(self.url) as response:
                return await response.json()

    loop = asyncio.new_event_loop()
    asyncio.set_event_loop(loop)
    data = loop.run_until_complete(fetch_metrics())
    loop.close()

    self._process_metrics(data)
```

## Documentation

### 1. README Structure

```markdown
# Agent Check: Integration Name

## Overview

- What the integration does
- Value proposition for customers
- What data it monitors

## Setup

### Installation

- Step-by-step installation
- Prerequisites

### Configuration

- Required parameters
- Optional parameters
- Example configurations

## Data Collected

### Metrics

- List of metrics with descriptions
- Metric types and units

### Events

- Events the integration creates

### Service Checks

- Health checks provided

## Troubleshooting

- Common issues and solutions
- Log locations
- Support information
```

### 2. Code Documentation

```python
def collect_metrics(self):
    """
    Collect metrics from the service.

    This method fetches metrics from the service API and submits them
    to Datadog. It handles errors gracefully and logs issues.

    Raises:
        ConnectionError: If unable to connect to service
        HTTPError: If service returns HTTP error
        ValueError: If response data is invalid
    """
    pass
```

### 3. Configuration Documentation

```yaml
## @param url - string - required
## The URL of your service to monitor.
##
## This should be the base URL of your service API.
## Example: https://api.example.com
#
url: <URL>
```

## Security

### 1. Credential Handling

```python
def _setup_authentication(self):
    """Setup authentication securely."""
    api_key = self.instance.get('api_key')
    if api_key:
        # Don't log the actual key
        self.log.debug("Using API key authentication")
        self.http.options['headers']['Authorization'] = f'Bearer {api_key}'
```

### 2. Input Validation

```python
def _validate_input(self, data):
    """Validate input data for security."""
    if not isinstance(data, dict):
        raise ValueError("Data must be a dictionary")

    # Check for potentially dangerous content
    dangerous_keys = ['__class__', '__import__', 'eval', 'exec']
    for key in data.keys():
        if any(dangerous in str(key).lower() for dangerous in dangerous_keys):
            raise ValueError(f"Potentially dangerous key: {key}")
```

### 3. URL Validation

```python
def _validate_url(self, url):
    """Validate URL for security."""
    from urllib.parse import urlparse

    parsed = urlparse(url)
    if parsed.scheme not in ['http', 'https']:
        raise ValueError("URL must use http or https scheme")

    if not parsed.netloc:
        raise ValueError("URL must have a valid hostname")
```

## Monitoring

### 1. Self-Monitoring

```python
def check(self, _):
    """Main check with self-monitoring."""
    start_time = time.time()

    try:
        self.collect_metrics()
        self.service_check('integration.can_connect', AgentCheck.OK)
    except Exception as e:
        self.log.error("Check failed: %s", str(e))
        self.service_check('integration.can_connect', AgentCheck.CRITICAL)
    finally:
        # Submit check duration metric
        duration = time.time() - start_time
        self.gauge('check.duration', duration, tags=self.get_common_tags())
```

### 2. Error Tracking

```python
def _track_error(self, error_type, error_message):
    """Track errors for monitoring."""
    self.gauge('errors.count', 1, tags=self.get_common_tags() + [f'error_type:{error_type}'])
    self.log.error("%s: %s", error_type, error_message)
```

## Conclusion

Following these best practices will help you create reliable, maintainable, and secure Datadog integrations. Always test thoroughly and document your code well.
