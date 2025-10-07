"""
Basic Integration Template

This template provides a foundation for creating Datadog agent-based integrations.
Copy this template and customize it for your specific integration needs.
"""

from typing import Any, Dict, List, Optional
import time
import json
from datadog_checks.base import AgentCheck
from datadog_checks.base.utils.common import get_docker_hostname


class BasicIntegrationCheck(AgentCheck):
    """
    Basic integration check template.
    
    This class provides a foundation for collecting metrics from your service.
    Customize the methods below for your specific integration needs.
    """
    
    # This will be the prefix of every metric the integration sends
    __NAMESPACE__ = 'basic_integration'
    
    def __init__(self, name, init_config, instances):
        super(BasicIntegrationCheck, self).__init__(name, init_config, instances)
        
        # Initialize configuration from instance
        self.url = self.instance.get('url')
        self.api_key = self.instance.get('api_key')
        self.timeout = self.instance.get('timeout', 10)
        self.tags = self.instance.get('tags', [])
        
        # Validate required configuration
        if not self.url:
            raise ValueError("URL is required")
        
        # Set up HTTP client
        self.http.options['timeout'] = self.timeout
        
        # Add authentication if API key is provided
        if self.api_key:
            self.http.options['headers']['Authorization'] = f'Bearer {self.api_key}'
    
    def check(self, _):
        """
        Main check method called by the agent.
        
        This method is called periodically by the Datadog agent.
        Implement your metric collection logic here.
        """
        try:
            # Collect metrics
            self.collect_metrics()
            
            # Perform health checks
            self.collect_health_checks()
            
            # Submit service check
            self.service_check('basic_integration.can_connect', AgentCheck.OK)
            
        except Exception as e:
            self.log.error("Error during check: %s", str(e))
            self.service_check('basic_integration.can_connect', AgentCheck.CRITICAL)
    
    def collect_metrics(self):
        """
        Collect and submit metrics from your service.
        
        Customize this method to collect metrics specific to your integration.
        """
        try:
            # Example: Make HTTP request to collect metrics
            response = self.http.get(f"{self.url}/api/metrics")
            response.raise_for_status()
            
            data = response.json()
            
            # Process and submit metrics
            self._process_metrics(data)
            
        except Exception as e:
            self.log.error("Failed to collect metrics: %s", str(e))
            raise
    
    def collect_health_checks(self):
        """
        Perform health checks on your service.
        
        Customize this method to implement health checks specific to your service.
        """
        try:
            # Example: Check service health endpoint
            response = self.http.get(f"{self.url}/health")
            response.raise_for_status()
            
            health_data = response.json()
            status = health_data.get('status', 'unknown')
            
            # Submit health check metric
            health_value = 1 if status == 'healthy' else 0
            self.gauge('health.status', health_value, tags=self.get_common_tags())
            
        except Exception as e:
            self.log.error("Health check failed: %s", str(e))
            self.gauge('health.status', 0, tags=self.get_common_tags())
    
    def _process_metrics(self, data: Dict[str, Any]):
        """
        Process raw data and submit metrics.
        
        Args:
            data: Raw data from your service
        """
        # Example: Process counter metrics
        if 'counters' in data:
            for counter in data['counters']:
                self.monotonic_count(
                    f"counter.{counter['name']}",
                    counter['value'],
                    tags=self.get_common_tags() + counter.get('tags', [])
                )
        
        # Example: Process gauge metrics
        if 'gauges' in data:
            for gauge in data['gauges']:
                self.gauge(
                    f"gauge.{gauge['name']}",
                    gauge['value'],
                    tags=self.get_common_tags() + gauge.get('tags', [])
                )
        
        # Example: Process rate metrics
        if 'rates' in data:
            for rate in data['rates']:
                self.rate(
                    f"rate.{rate['name']}",
                    rate['value'],
                    tags=self.get_common_tags() + rate.get('tags', [])
                )
    
    def get_common_tags(self) -> List[str]:
        """
        Get common tags for all metrics.
        
        Returns:
            List of common tags
        """
        tags = self.tags.copy()
        tags.append(f'url:{self.url}')
        return tags
    
    def submit_event(self, title: str, text: str, alert_type: str = 'info', tags: Optional[List[str]] = None):
        """
        Submit an event to Datadog.
        
        Args:
            title: Event title
            text: Event description
            alert_type: Type of alert (info, warning, error, success)
            tags: Optional list of tags
        """
        event_data = {
            'timestamp': int(time.time()),
            'event_type': alert_type,
            'msg_title': title,
            'msg_text': text,
            'tags': tags or self.get_common_tags()
        }
        
        self.event(event_data)
