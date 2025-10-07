"""
HTTP Request Error Handling Patterns

This file contains common error handling patterns for HTTP requests
in Datadog integrations.
"""

import time
from typing import Optional, Dict, Any
from requests.exceptions import ConnectionError, HTTPError, Timeout, RequestException
from datadog_checks.base import AgentCheck


class HttpRequestHandler:
    """Helper class for handling HTTP requests with proper error handling."""
    
    def __init__(self, check: AgentCheck, base_url: str, timeout: int = 10):
        self.check = check
        self.base_url = base_url
        self.timeout = timeout
    
    def make_request(self, endpoint: str, method: str = 'GET', 
                    data: Optional[Dict[str, Any]] = None, 
                    retry_count: int = 3, 
                    retry_delay: float = 1.0) -> Optional[Dict[str, Any]]:
        """
        Make HTTP request with comprehensive error handling.
        
        Args:
            endpoint: API endpoint to call
            method: HTTP method (GET, POST, etc.)
            data: Request data for POST requests
            retry_count: Number of retries for transient failures
            retry_delay: Delay between retries in seconds
            
        Returns:
            Response data as dictionary, or None if all retries failed
        """
        url = f"{self.base_url.rstrip('/')}{endpoint}"
        
        for attempt in range(retry_count + 1):
            try:
                # Make the request
                if method.upper() == 'GET':
                    response = self.check.http.get(url, timeout=self.timeout)
                elif method.upper() == 'POST':
                    response = self.check.http.post(url, json=data, timeout=self.timeout)
                else:
                    raise ValueError(f"Unsupported HTTP method: {method}")
                
                # Check for HTTP errors
                response.raise_for_status()
                
                # Parse JSON response
                try:
                    return response.json()
                except ValueError as e:
                    self.check.log.error("Failed to parse JSON response from %s: %s", url, str(e))
                    return None
                
            except ConnectionError as e:
                self.check.log.error("Connection error for %s (attempt %d/%d): %s", 
                                   url, attempt + 1, retry_count + 1, str(e))
                if attempt < retry_count:
                    time.sleep(retry_delay * (2 ** attempt))  # Exponential backoff
                    continue
                else:
                    self.check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                                           message=f"Connection failed: {str(e)}")
                    return None
                    
            except Timeout as e:
                self.check.log.error("Timeout error for %s (attempt %d/%d): %s", 
                                   url, attempt + 1, retry_count + 1, str(e))
                if attempt < retry_count:
                    time.sleep(retry_delay * (2 ** attempt))
                    continue
                else:
                    self.check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                                           message=f"Request timeout: {str(e)}")
                    return None
                    
            except HTTPError as e:
                status_code = e.response.status_code if e.response else 0
                self.check.log.error("HTTP error for %s (attempt %d/%d): %s (status: %d)", 
                                   url, attempt + 1, retry_count + 1, str(e), status_code)
                
                # Don't retry on client errors (4xx)
                if 400 <= status_code < 500:
                    self.check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                                           message=f"HTTP {status_code}: {str(e)}")
                    return None
                
                # Retry on server errors (5xx)
                if attempt < retry_count:
                    time.sleep(retry_delay * (2 ** attempt))
                    continue
                else:
                    self.check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                                           message=f"HTTP {status_code}: {str(e)}")
                    return None
                    
            except RequestException as e:
                self.check.log.error("Request error for %s (attempt %d/%d): %s", 
                                   url, attempt + 1, retry_count + 1, str(e))
                if attempt < retry_count:
                    time.sleep(retry_delay * (2 ** attempt))
                    continue
                else:
                    self.check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                                           message=f"Request failed: {str(e)}")
                    return None
                    
            except Exception as e:
                self.check.log.error("Unexpected error for %s: %s", url, str(e))
                self.check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                                       message=f"Unexpected error: {str(e)}")
                return None
        
        return None
    
    def make_request_with_circuit_breaker(self, endpoint: str, 
                                         failure_threshold: int = 5,
                                         timeout: int = 60) -> Optional[Dict[str, Any]]:
        """
        Make HTTP request with circuit breaker pattern.
        
        Args:
            endpoint: API endpoint to call
            failure_threshold: Number of failures before opening circuit
            timeout: Timeout in seconds before resetting circuit
            
        Returns:
            Response data as dictionary, or None if circuit is open
        """
        # Check if circuit is open
        if hasattr(self, '_circuit_open') and self._circuit_open:
            if time.time() - self._last_failure_time < timeout:
                self.check.log.warning("Circuit breaker is open, skipping request to %s", endpoint)
                return None
            else:
                # Reset circuit breaker
                self._circuit_open = False
                self._failure_count = 0
                self.check.log.info("Circuit breaker reset")
        
        # Make the request
        result = self.make_request(endpoint)
        
        if result is None:
            # Handle failure
            if not hasattr(self, '_failure_count'):
                self._failure_count = 0
                self._circuit_open = False
            
            self._failure_count += 1
            self._last_failure_time = time.time()
            
            if self._failure_count >= failure_threshold:
                self._circuit_open = True
                self.check.log.error("Circuit breaker opened after %d failures", self._failure_count)
        else:
            # Reset failure count on success
            if hasattr(self, '_failure_count'):
                self._failure_count = 0
        
        return result


def handle_http_errors(check: AgentCheck, url: str, response_data: Optional[Dict[str, Any]]):
    """
    Handle HTTP errors and submit appropriate service checks.
    
    Args:
        check: AgentCheck instance
        url: URL that was requested
        response_data: Response data (None if request failed)
    """
    if response_data is None:
        check.service_check('integration.can_connect', AgentCheck.CRITICAL, 
                          message=f"Failed to connect to {url}")
    else:
        check.service_check('integration.can_connect', AgentCheck.OK)


def validate_response_data(check: AgentCheck, data: Dict[str, Any], 
                         required_fields: list) -> bool:
    """
    Validate response data has required fields.
    
    Args:
        check: AgentCheck instance
        data: Response data to validate
        required_fields: List of required field names
        
    Returns:
        True if valid, False otherwise
    """
    if not isinstance(data, dict):
        check.log.error("Invalid response data: expected dict, got %s", type(data).__name__)
        return False
    
    missing_fields = [field for field in required_fields if field not in data]
    if missing_fields:
        check.log.error("Missing required fields in response: %s", missing_fields)
        return False
    
    return True


def safe_metric_submission(check: AgentCheck, metric_name: str, value: Any, 
                          tags: list = None, metric_type: str = 'gauge'):
    """
    Safely submit a metric with error handling.
    
    Args:
        check: AgentCheck instance
        metric_name: Name of the metric
        value: Metric value
        tags: List of tags
        metric_type: Type of metric (gauge, counter, rate, etc.)
    """
    try:
        # Validate value
        if value is None:
            check.log.warning("Skipping metric %s: value is None", metric_name)
            return
        
        # Convert to float if possible
        try:
            float_value = float(value)
        except (ValueError, TypeError):
            check.log.warning("Skipping metric %s: invalid value %s", metric_name, value)
            return
        
        # Submit metric based on type
        if metric_type == 'gauge':
            check.gauge(metric_name, float_value, tags=tags or [])
        elif metric_type == 'counter':
            check.monotonic_count(metric_name, float_value, tags=tags or [])
        elif metric_type == 'rate':
            check.rate(metric_name, float_value, tags=tags or [])
        else:
            check.log.error("Unknown metric type: %s", metric_type)
            
    except Exception as e:
        check.log.error("Failed to submit metric %s: %s", metric_name, str(e))
