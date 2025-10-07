"""
HTTP API Integration Example

This example shows how to create an integration for monitoring HTTP APIs.
It demonstrates common patterns for API monitoring including authentication,
rate limiting, error handling, and metric collection.
"""

import time
import json
from typing import Any, Dict, List, Optional
from datadog_checks.base import AgentCheck
from datadog_checks.base.utils.common import get_docker_hostname
import requests
from requests.exceptions import ConnectionError, HTTPError, Timeout, RequestException


class HttpApiCheck(AgentCheck):
    """
    HTTP API integration for monitoring REST/GraphQL APIs.
    
    This integration demonstrates:
    - HTTP authentication (API key, OAuth, Basic Auth)
    - Rate limiting and retry logic
    - Error handling and circuit breaker patterns
    - Custom metric collection
    - Service health monitoring
    """
    
    __NAMESPACE__ = 'http_api'
    
    def __init__(self, name, init_config, instances):
        super(HttpApiCheck, self).__init__(name, init_config, instances)
        
        # Configuration
        self.url = self.instance.get('url')
        self.api_key = self.instance.get('api_key')
        self.username = self.instance.get('username')
        self.password = self.instance.get('password')
        self.auth_type = self.instance.get('auth_type', 'api_key')  # api_key, basic, oauth
        self.timeout = self.instance.get('timeout', 10)
        self.retry_count = self.instance.get('retry_count', 3)
        self.retry_delay = self.instance.get('retry_delay', 1)
        self.tags = self.instance.get('tags', [])
        
        # Rate limiting
        self.rate_limit = self.instance.get('rate_limit', 100)  # requests per minute
        self.rate_limit_window = 60  # seconds
        self.request_times = []
        
        # Circuit breaker
        self.circuit_breaker_threshold = self.instance.get('circuit_breaker_threshold', 5)
        self.circuit_breaker_timeout = self.instance.get('circuit_breaker_timeout', 60)
        self.failure_count = 0
        self.last_failure_time = 0
        self.circuit_open = False
        
        # Validate configuration
        if not self.url:
            raise ValueError("URL is required")
        
        # Setup authentication
        self._setup_auth()
        
        # Setup HTTP client
        self.http.options['timeout'] = self.timeout
    
    def _setup_auth(self):
        """Setup authentication based on auth_type."""
        if self.auth_type == 'api_key' and self.api_key:
            self.http.options['headers']['Authorization'] = f'Bearer {self.api_key}'
        elif self.auth_type == 'basic' and self.username and self.password:
            self.http.options['auth'] = (self.username, self.password)
        elif self.auth_type == 'oauth' and self.api_key:
            # For OAuth, you might need to get a token first
            self._get_oauth_token()
    
    def _get_oauth_token(self):
        """Get OAuth token (simplified example)."""
        try:
            # This is a simplified example - implement based on your OAuth flow
            token_response = self.http.post(
                f"{self.url}/oauth/token",
                data={
                    'grant_type': 'client_credentials',
                    'client_id': self.username,
                    'client_secret': self.password
                }
            )
            token_data = token_response.json()
            self.http.options['headers']['Authorization'] = f"Bearer {token_data['access_token']}"
        except Exception as e:
            self.log.error("Failed to get OAuth token: %s", str(e))
    
    def check(self, _):
        """Main check method."""
        try:
            # Check circuit breaker
            if self._is_circuit_open():
                self.log.warning("Circuit breaker is open, skipping check")
                self.service_check('http_api.can_connect', AgentCheck.WARNING, 
                                 message="Circuit breaker is open")
                return
            
            # Check rate limiting
            if not self._check_rate_limit():
                self.log.warning("Rate limit exceeded, skipping check")
                return
            
            # Collect metrics
            self.collect_api_metrics()
            self.collect_health_metrics()
            
            # Reset failure count on success
            self.failure_count = 0
            self.service_check('http_api.can_connect', AgentCheck.OK)
            
        except Exception as e:
            self.log.error("Error during check: %s", str(e))
            self._handle_failure()
            self.service_check('http_api.can_connect', AgentCheck.CRITICAL)
    
    def _is_circuit_open(self) -> bool:
        """Check if circuit breaker is open."""
        if not self.circuit_open:
            return False
        
        # Check if timeout has passed
        if time.time() - self.last_failure_time > self.circuit_breaker_timeout:
            self.circuit_open = False
            self.failure_count = 0
            self.log.info("Circuit breaker reset")
            return False
        
        return True
    
    def _check_rate_limit(self) -> bool:
        """Check if we're within rate limits."""
        current_time = time.time()
        
        # Remove old requests outside the window
        self.request_times = [t for t in self.request_times 
                            if current_time - t < self.rate_limit_window]
        
        # Check if we're within the limit
        if len(self.request_times) >= self.rate_limit:
            return False
        
        # Record this request
        self.request_times.append(current_time)
        return True
    
    def _handle_failure(self):
        """Handle failure for circuit breaker."""
        self.failure_count += 1
        self.last_failure_time = time.time()
        
        if self.failure_count >= self.circuit_breaker_threshold:
            self.circuit_open = True
            self.log.error("Circuit breaker opened after %d failures", self.failure_count)
    
    def collect_api_metrics(self):
        """Collect metrics from API endpoints."""
        endpoints = self.instance.get('endpoints', ['/health', '/metrics'])
        
        for endpoint in endpoints:
            try:
                self._collect_endpoint_metrics(endpoint)
            except Exception as e:
                self.log.error("Failed to collect metrics from %s: %s", endpoint, str(e))
    
    def _collect_endpoint_metrics(self, endpoint: str):
        """Collect metrics from a specific endpoint."""
        url = f"{self.url.rstrip('/')}{endpoint}"
        
        # Measure response time
        start_time = time.time()
        
        try:
            response = self.http.get(url)
            response_time = time.time() - start_time
            
            # Submit response time metric
            self.gauge('response_time', response_time, tags=self.get_common_tags() + [f'endpoint:{endpoint}'])
            
            # Submit status code metric
            self.gauge('status_code', response.status_code, tags=self.get_common_tags() + [f'endpoint:{endpoint}'])
            
            # Process response data if it's JSON
            if response.headers.get('content-type', '').startswith('application/json'):
                try:
                    data = response.json()
                    self._process_json_metrics(data, endpoint)
                except json.JSONDecodeError:
                    self.log.warning("Failed to parse JSON from %s", endpoint)
            
            # Submit success/failure metric
            success = 1 if response.status_code < 400 else 0
            self.gauge('success', success, tags=self.get_common_tags() + [f'endpoint:{endpoint}'])
            
        except (ConnectionError, Timeout) as e:
            self.log.error("Connection error for %s: %s", endpoint, str(e))
            self.gauge('success', 0, tags=self.get_common_tags() + [f'endpoint:{endpoint}'])
            raise
        except HTTPError as e:
            self.log.error("HTTP error for %s: %s", endpoint, str(e))
            self.gauge('success', 0, tags=self.get_common_tags() + [f'endpoint:{endpoint}'])
            raise
    
    def _process_json_metrics(self, data: Dict[str, Any], endpoint: str):
        """Process JSON response data for metrics."""
        # Example: Process common API metrics
        if 'metrics' in data:
            for metric in data['metrics']:
                metric_name = metric.get('name', 'unknown')
                metric_value = metric.get('value', 0)
                metric_type = metric.get('type', 'gauge')
                
                tags = self.get_common_tags() + [f'endpoint:{endpoint}']
                tags.extend(metric.get('tags', []))
                
                if metric_type == 'counter':
                    self.monotonic_count(f'metrics.{metric_name}', metric_value, tags=tags)
                elif metric_type == 'gauge':
                    self.gauge(f'metrics.{metric_name}', metric_value, tags=tags)
                elif metric_type == 'rate':
                    self.rate(f'metrics.{metric_name}', metric_value, tags=tags)
        
        # Example: Process health status
        if 'status' in data:
            status_value = 1 if data['status'] == 'healthy' else 0
            self.gauge('health.status', status_value, tags=self.get_common_tags() + [f'endpoint:{endpoint}'])
    
    def collect_health_metrics(self):
        """Collect health-related metrics."""
        try:
            # Check API health endpoint
            health_url = f"{self.url.rstrip('/')}/health"
            response = self.http.get(health_url)
            
            if response.status_code == 200:
                health_data = response.json()
                
                # Submit health metrics
                self.gauge('health.available', 1, tags=self.get_common_tags())
                
                # Process health data
                if 'uptime' in health_data:
                    self.gauge('health.uptime', health_data['uptime'], tags=self.get_common_tags())
                
                if 'version' in health_data:
                    self.gauge('health.version', 1, tags=self.get_common_tags() + [f"version:{health_data['version']}"])
                
            else:
                self.gauge('health.available', 0, tags=self.get_common_tags())
                
        except Exception as e:
            self.log.error("Health check failed: %s", str(e))
            self.gauge('health.available', 0, tags=self.get_common_tags())
    
    def get_common_tags(self) -> List[str]:
        """Get common tags for all metrics."""
        tags = self.tags.copy()
        tags.append(f'url:{self.url}')
        return tags
    
    def submit_api_event(self, title: str, text: str, alert_type: str = 'info', 
                        tags: Optional[List[str]] = None, aggregation_key: Optional[str] = None):
        """Submit an API-related event."""
        event_data = {
            'timestamp': int(time.time()),
            'event_type': alert_type,
            'msg_title': title,
            'msg_text': text,
            'tags': tags or self.get_common_tags(),
            'aggregation_key': aggregation_key
        }
        
        self.event(event_data)
