"""
Unit tests for basic integration template.

This file provides example unit tests for the basic integration template.
Customize these tests for your specific integration needs.
"""

import pytest
from unittest.mock import patch, MagicMock
from datadog_checks.basic_integration import BasicIntegrationCheck
from datadog_checks.base import AgentCheck


class TestBasicIntegration:
    """Test cases for BasicIntegrationCheck."""
    
    def test_check_initialization(self):
        """Test that the check initializes properly."""
        instance = {
            'url': 'https://api.example.com',
            'api_key': 'test-key',
            'timeout': 5,
            'tags': ['env:test']
        }
        
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        assert check.__NAMESPACE__ == 'basic_integration'
        assert check.url == 'https://api.example.com'
        assert check.api_key == 'test-key'
        assert check.timeout == 5
        assert 'env:test' in check.tags
    
    def test_check_initialization_without_api_key(self):
        """Test initialization without API key."""
        instance = {
            'url': 'https://api.example.com'
        }
        
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        assert check.url == 'https://api.example.com'
        assert check.api_key is None
    
    def test_check_initialization_missing_url(self):
        """Test that missing URL raises ValueError."""
        instance = {}
        
        with pytest.raises(ValueError, match="URL is required"):
            BasicIntegrationCheck('basic_integration', {}, [instance])
    
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.http')
    def test_collect_metrics_success(self, mock_http):
        """Test successful metrics collection."""
        # Setup
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock HTTP response
        mock_response = MagicMock()
        mock_response.json.return_value = {
            'counters': [
                {'name': 'requests', 'value': 100, 'tags': ['endpoint:api']}
            ],
            'gauges': [
                {'name': 'memory_usage', 'value': 75.5, 'tags': ['component:cache']}
            ],
            'rates': [
                {'name': 'requests_per_second', 'value': 10.5, 'tags': ['method:GET']}
            ]
        }
        mock_http.get.return_value = mock_response
        
        # Execute
        check.collect_metrics()
        
        # Verify HTTP call
        mock_http.get.assert_called_once_with('https://api.example.com/api/metrics')
    
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.http')
    def test_collect_metrics_http_error(self, mock_http):
        """Test metrics collection with HTTP error."""
        # Setup
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock HTTP error
        mock_http.get.side_effect = Exception("Connection failed")
        
        # Execute and verify exception is raised
        with pytest.raises(Exception, match="Connection failed"):
            check.collect_metrics()
    
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.http')
    def test_collect_health_checks_success(self, mock_http):
        """Test successful health check collection."""
        # Setup
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock HTTP response
        mock_response = MagicMock()
        mock_response.json.return_value = {'status': 'healthy'}
        mock_http.get.return_value = mock_response
        
        # Execute
        check.collect_health_checks()
        
        # Verify HTTP call
        mock_http.get.assert_called_once_with('https://api.example.com/health')
    
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.http')
    def test_collect_health_checks_failure(self, mock_http):
        """Test health check collection with failure."""
        # Setup
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock HTTP error
        mock_http.get.side_effect = Exception("Health check failed")
        
        # Execute (should not raise exception)
        check.collect_health_checks()
    
    def test_get_common_tags(self):
        """Test common tags generation."""
        instance = {
            'url': 'https://api.example.com',
            'tags': ['env:test', 'service:api']
        }
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        common_tags = check.get_common_tags()
        
        assert 'env:test' in common_tags
        assert 'service:api' in common_tags
        assert 'url:https://api.example.com' in common_tags
    
    def test_submit_event(self):
        """Test event submission."""
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock the event method
        with patch.object(check, 'event') as mock_event:
            check.submit_event(
                title="Test Event",
                text="This is a test event",
                alert_type="info",
                tags=['test:tag']
            )
            
            # Verify event was called
            mock_event.assert_called_once()
            event_data = mock_event.call_args[0][0]
            
            assert event_data['msg_title'] == "Test Event"
            assert event_data['msg_text'] == "This is a test event"
            assert event_data['event_type'] == "info"
            assert 'test:tag' in event_data['tags']
    
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.collect_metrics')
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.collect_health_checks')
    def test_check_success(self, mock_health, mock_metrics):
        """Test successful check execution."""
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock service_check method
        with patch.object(check, 'service_check') as mock_service_check:
            check.check({})
            
            # Verify methods were called
            mock_metrics.assert_called_once()
            mock_health.assert_called_once()
            mock_service_check.assert_called_once_with('basic_integration.can_connect', AgentCheck.OK)
    
    @patch('datadog_checks.basic_integration.BasicIntegrationCheck.collect_metrics')
    def test_check_failure(self, mock_metrics):
        """Test check execution with failure."""
        instance = {'url': 'https://api.example.com'}
        check = BasicIntegrationCheck('basic_integration', {}, [instance])
        
        # Mock metrics collection to raise exception
        mock_metrics.side_effect = Exception("Collection failed")
        
        # Mock service_check method
        with patch.object(check, 'service_check') as mock_service_check:
            check.check({})
            
            # Verify service check was called with CRITICAL status
            mock_service_check.assert_called_once_with('basic_integration.can_connect', AgentCheck.CRITICAL)
