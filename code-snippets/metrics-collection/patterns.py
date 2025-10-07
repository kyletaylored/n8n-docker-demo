"""
Metrics Collection Patterns

This file contains common patterns for collecting and submitting metrics
in Datadog integrations.
"""

import time
from typing import Any, Dict, List, Optional, Union
from datadog_checks.base import AgentCheck


class MetricsCollector:
    """Helper class for collecting and submitting metrics."""
    
    def __init__(self, check: AgentCheck, namespace: str = ''):
        self.check = check
        self.namespace = namespace
        self.metrics_cache = {}
    
    def submit_gauge(self, metric_name: str, value: Union[int, float], 
                    tags: Optional[List[str]] = None, 
                    hostname: Optional[str] = None):
        """Submit a gauge metric."""
        full_name = self._get_full_metric_name(metric_name)
        self.check.gauge(full_name, value, tags=tags or [], hostname=hostname)
    
    def submit_counter(self, metric_name: str, value: Union[int, float], 
                      tags: Optional[List[str]] = None,
                      hostname: Optional[str] = None):
        """Submit a counter metric."""
        full_name = self._get_full_metric_name(metric_name)
        self.check.monotonic_count(full_name, value, tags=tags or [], hostname=hostname)
    
    def submit_rate(self, metric_name: str, value: Union[int, float], 
                   tags: Optional[List[str]] = None,
                   hostname: Optional[str] = None):
        """Submit a rate metric."""
        full_name = self._get_full_metric_name(metric_name)
        self.check.rate(full_name, value, tags=tags or [], hostname=hostname)
    
    def submit_histogram(self, metric_name: str, value: Union[int, float], 
                        tags: Optional[List[str]] = None,
                        hostname: Optional[str] = None):
        """Submit a histogram metric."""
        full_name = self._get_full_metric_name(metric_name)
        self.check.histogram(full_name, value, tags=tags or [], hostname=hostname)
    
    def _get_full_metric_name(self, metric_name: str) -> str:
        """Get full metric name with namespace."""
        if self.namespace:
            return f"{self.namespace}.{metric_name}"
        return metric_name
    
    def collect_metrics_from_dict(self, data: Dict[str, Any], 
                                prefix: str = '', 
                                tags: Optional[List[str]] = None):
        """
        Collect metrics from a dictionary structure.
        
        Args:
            data: Dictionary containing metric data
            prefix: Prefix for metric names
            tags: Common tags for all metrics
        """
        for key, value in data.items():
            if isinstance(value, (int, float)):
                metric_name = f"{prefix}.{key}" if prefix else key
                self.submit_gauge(metric_name, value, tags=tags)
            elif isinstance(value, dict):
                # Recursively process nested dictionaries
                new_prefix = f"{prefix}.{key}" if prefix else key
                self.collect_metrics_from_dict(value, new_prefix, tags)
            elif isinstance(value, list):
                # Process list of metrics
                for i, item in enumerate(value):
                    if isinstance(item, dict):
                        item_prefix = f"{prefix}.{key}.{i}" if prefix else f"{key}.{i}"
                        self.collect_metrics_from_dict(item, item_prefix, tags)
    
    def collect_metrics_with_validation(self, metrics_data: List[Dict[str, Any]], 
                                      required_fields: List[str] = None):
        """
        Collect metrics with validation.
        
        Args:
            metrics_data: List of metric dictionaries
            required_fields: List of required fields for each metric
        """
        required_fields = required_fields or ['name', 'value']
        
        for metric in metrics_data:
            if not self._validate_metric_data(metric, required_fields):
                continue
            
            metric_name = metric['name']
            metric_value = metric['value']
            metric_type = metric.get('type', 'gauge')
            metric_tags = metric.get('tags', [])
            
            # Submit based on type
            if metric_type == 'gauge':
                self.submit_gauge(metric_name, metric_value, tags=metric_tags)
            elif metric_type == 'counter':
                self.submit_counter(metric_name, metric_value, tags=metric_tags)
            elif metric_type == 'rate':
                self.submit_rate(metric_name, metric_value, tags=metric_tags)
            elif metric_type == 'histogram':
                self.submit_histogram(metric_name, metric_value, tags=metric_tags)
            else:
                self.check.log.warning("Unknown metric type %s for metric %s", 
                                     metric_type, metric_name)
    
    def _validate_metric_data(self, metric: Dict[str, Any], 
                            required_fields: List[str]) -> bool:
        """Validate metric data."""
        for field in required_fields:
            if field not in metric:
                self.check.log.warning("Missing required field %s in metric data", field)
                return False
        
        # Validate value
        try:
            float(metric['value'])
        except (ValueError, TypeError):
            self.check.log.warning("Invalid metric value %s for metric %s", 
                                 metric['value'], metric['name'])
            return False
        
        return True


def collect_system_metrics(check: AgentCheck, system_data: Dict[str, Any], 
                         tags: Optional[List[str]] = None):
    """
    Collect system-level metrics from data.
    
    Args:
        check: AgentCheck instance
        system_data: System data dictionary
        tags: Common tags
    """
    tags = tags or []
    
    # CPU metrics
    if 'cpu' in system_data:
        cpu_data = system_data['cpu']
        if 'usage_percent' in cpu_data:
            check.gauge('system.cpu.usage', cpu_data['usage_percent'], tags=tags)
        if 'load_average' in cpu_data:
            check.gauge('system.cpu.load_1', cpu_data['load_average'][0], tags=tags)
            check.gauge('system.cpu.load_5', cpu_data['load_average'][1], tags=tags)
            check.gauge('system.cpu.load_15', cpu_data['load_average'][2], tags=tags)
    
    # Memory metrics
    if 'memory' in system_data:
        memory_data = system_data['memory']
        if 'total' in memory_data:
            check.gauge('system.memory.total', memory_data['total'], tags=tags)
        if 'used' in memory_data:
            check.gauge('system.memory.used', memory_data['used'], tags=tags)
        if 'free' in memory_data:
            check.gauge('system.memory.free', memory_data['free'], tags=tags)
    
    # Disk metrics
    if 'disk' in system_data:
        for disk_name, disk_data in system_data['disk'].items():
            disk_tags = tags + [f'disk:{disk_name}']
            if 'total' in disk_data:
                check.gauge('system.disk.total', disk_data['total'], tags=disk_tags)
            if 'used' in disk_data:
                check.gauge('system.disk.used', disk_data['used'], tags=disk_tags)
            if 'free' in disk_data:
                check.gauge('system.disk.free', disk_data['free'], tags=disk_tags)


def collect_application_metrics(check: AgentCheck, app_data: Dict[str, Any], 
                              tags: Optional[List[str]] = None):
    """
    Collect application-level metrics from data.
    
    Args:
        check: AgentCheck instance
        app_data: Application data dictionary
        tags: Common tags
    """
    tags = tags or []
    
    # Request metrics
    if 'requests' in app_data:
        req_data = app_data['requests']
        if 'total' in req_data:
            check.monotonic_count('app.requests.total', req_data['total'], tags=tags)
        if 'successful' in req_data:
            check.monotonic_count('app.requests.successful', req_data['successful'], tags=tags)
        if 'failed' in req_data:
            check.monotonic_count('app.requests.failed', req_data['failed'], tags=tags)
        if 'rate' in req_data:
            check.rate('app.requests.rate', req_data['rate'], tags=tags)
    
    # Response time metrics
    if 'response_time' in app_data:
        resp_data = app_data['response_time']
        if 'avg' in resp_data:
            check.gauge('app.response_time.avg', resp_data['avg'], tags=tags)
        if 'p95' in resp_data:
            check.gauge('app.response_time.p95', resp_data['p95'], tags=tags)
        if 'p99' in resp_data:
            check.gauge('app.response_time.p99', resp_data['p99'], tags=tags)
    
    # Error metrics
    if 'errors' in app_data:
        error_data = app_data['errors']
        if 'count' in error_data:
            check.monotonic_count('app.errors.count', error_data['count'], tags=tags)
        if 'rate' in error_data:
            check.rate('app.errors.rate', error_data['rate'], tags=tags)


def collect_health_metrics(check: AgentCheck, health_data: Dict[str, Any], 
                          tags: Optional[List[str]] = None):
    """
    Collect health-related metrics from data.
    
    Args:
        check: AgentCheck instance
        health_data: Health data dictionary
        tags: Common tags
    """
    tags = tags or []
    
    # Health status
    if 'status' in health_data:
        status_value = 1 if health_data['status'] == 'healthy' else 0
        check.gauge('health.status', status_value, tags=tags)
    
    # Uptime
    if 'uptime' in health_data:
        check.gauge('health.uptime', health_data['uptime'], tags=tags)
    
    # Version
    if 'version' in health_data:
        version_tags = tags + [f"version:{health_data['version']}"]
        check.gauge('health.version', 1, tags=version_tags)
    
    # Dependencies
    if 'dependencies' in health_data:
        for dep_name, dep_status in health_data['dependencies'].items():
            dep_tags = tags + [f'dependency:{dep_name}']
            dep_value = 1 if dep_status == 'healthy' else 0
            check.gauge('health.dependency.status', dep_value, tags=dep_tags)


def submit_custom_metrics(check: AgentCheck, metrics: List[Dict[str, Any]], 
                        namespace: str = ''):
    """
    Submit custom metrics with flexible configuration.
    
    Args:
        check: AgentCheck instance
        metrics: List of metric dictionaries
        namespace: Optional namespace prefix
    """
    for metric in metrics:
        try:
            name = metric['name']
            value = metric['value']
            metric_type = metric.get('type', 'gauge')
            tags = metric.get('tags', [])
            hostname = metric.get('hostname')
            
            # Add namespace if provided
            if namespace:
                name = f"{namespace}.{name}"
            
            # Submit based on type
            if metric_type == 'gauge':
                check.gauge(name, value, tags=tags, hostname=hostname)
            elif metric_type == 'counter':
                check.monotonic_count(name, value, tags=tags, hostname=hostname)
            elif metric_type == 'rate':
                check.rate(name, value, tags=tags, hostname=hostname)
            elif metric_type == 'histogram':
                check.histogram(name, value, tags=tags, hostname=hostname)
            else:
                check.log.warning("Unknown metric type %s for metric %s", metric_type, name)
                
        except Exception as e:
            check.log.error("Failed to submit metric %s: %s", metric.get('name', 'unknown'), str(e))
