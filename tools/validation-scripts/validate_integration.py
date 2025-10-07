#!/usr/bin/env python3
"""
Integration Validation Script

This script validates a Datadog integration for common issues and best practices.
Run this script to check your integration before submission.
"""

import os
import sys
import json
import yaml
import re
from pathlib import Path
from typing import List, Dict, Any, Optional


class IntegrationValidator:
    """Validator for Datadog integrations."""
    
    def __init__(self, integration_path: str):
        self.integration_path = Path(integration_path)
        self.errors = []
        self.warnings = []
        self.info = []
    
    def validate(self) -> bool:
        """Run all validation checks."""
        print(f"Validating integration at: {self.integration_path}")
        print("=" * 50)
        
        # Check if path exists
        if not self.integration_path.exists():
            self.add_error("Integration path does not exist")
            return False
        
        # Run validation checks
        self.check_directory_structure()
        self.check_manifest()
        self.check_check_file()
        self.check_configuration()
        self.check_tests()
        self.check_documentation()
        self.check_metadata()
        
        # Print results
        self.print_results()
        
        return len(self.errors) == 0
    
    def add_error(self, message: str):
        """Add an error message."""
        self.errors.append(message)
    
    def add_warning(self, message: str):
        """Add a warning message."""
        self.warnings.append(message)
    
    def add_info(self, message: str):
        """Add an info message."""
        self.info.append(message)
    
    def check_directory_structure(self):
        """Check if directory structure is correct."""
        required_dirs = [
            'datadog_checks',
            'tests',
            'assets'
        ]
        
        for dir_name in required_dirs:
            dir_path = self.integration_path / dir_name
            if not dir_path.exists():
                self.add_error(f"Missing required directory: {dir_name}")
            else:
                self.add_info(f"Found directory: {dir_name}")
        
        # Check for check file
        check_file = self.integration_path / 'datadog_checks' / self.integration_path.name / 'check.py'
        if not check_file.exists():
            self.add_error("Missing check.py file")
        else:
            self.add_info("Found check.py file")
    
    def check_manifest(self):
        """Check manifest.json file."""
        manifest_path = self.integration_path / 'manifest.json'
        
        if not manifest_path.exists():
            self.add_error("Missing manifest.json file")
            return
        
        try:
            with open(manifest_path, 'r') as f:
                manifest = json.load(f)
            
            # Check required fields
            required_fields = [
                'manifest_version',
                'app_id',
                'display_on_public_website',
                'tile',
                'assets'
            ]
            
            for field in required_fields:
                if field not in manifest:
                    self.add_error(f"Missing required field in manifest: {field}")
                else:
                    self.add_info(f"Found manifest field: {field}")
            
            # Check tile fields
            if 'tile' in manifest:
                tile = manifest['tile']
                tile_fields = ['overview', 'configuration', 'support', 'changelog']
                for field in tile_fields:
                    if field not in tile:
                        self.add_warning(f"Missing tile field: {field}")
            
            # Check assets
            if 'assets' in manifest:
                assets = manifest['assets']
                if 'integration' not in assets:
                    self.add_error("Missing integration assets")
                else:
                    integration_assets = assets['integration']
                    if 'metrics' not in integration_assets:
                        self.add_warning("Missing metrics configuration")
                    if 'configuration' not in integration_assets:
                        self.add_warning("Missing configuration specification")
        
        except json.JSONDecodeError as e:
            self.add_error(f"Invalid JSON in manifest.json: {e}")
        except Exception as e:
            self.add_error(f"Error reading manifest.json: {e}")
    
    def check_check_file(self):
        """Check the main check file."""
        check_file = self.integration_path / 'datadog_checks' / self.integration_path.name / 'check.py'
        
        if not check_file.exists():
            return
        
        try:
            with open(check_file, 'r') as f:
                content = f.read()
            
            # Check for required imports
            required_imports = [
                'from datadog_checks.base import AgentCheck',
                'from typing import'
            ]
            
            for import_stmt in required_imports:
                if import_stmt not in content:
                    self.add_warning(f"Missing import: {import_stmt}")
            
            # Check for class definition
            if 'class' not in content:
                self.add_error("No class definition found")
            else:
                self.add_info("Found class definition")
            
            # Check for __NAMESPACE__
            if '__NAMESPACE__' not in content:
                self.add_warning("Missing __NAMESPACE__ definition")
            else:
                self.add_info("Found __NAMESPACE__ definition")
            
            # Check for check method
            if 'def check(' not in content:
                self.add_error("Missing check method")
            else:
                self.add_info("Found check method")
            
            # Check for error handling
            if 'try:' in content and 'except' in content:
                self.add_info("Found error handling")
            else:
                self.add_warning("No error handling found")
            
            # Check for logging
            if 'self.log.' in content:
                self.add_info("Found logging statements")
            else:
                self.add_warning("No logging found")
            
            # Check for service checks
            if 'service_check' in content:
                self.add_info("Found service check usage")
            else:
                self.add_warning("No service checks found")
        
        except Exception as e:
            self.add_error(f"Error reading check.py: {e}")
    
    def check_configuration(self):
        """Check configuration files."""
        # Check conf.yaml.example
        conf_file = self.integration_path / 'datadog_checks' / self.integration_path.name / 'data' / 'conf.yaml.example'
        
        if not conf_file.exists():
            self.add_error("Missing conf.yaml.example file")
            return
        
        try:
            with open(conf_file, 'r') as f:
                content = f.read()
            
            # Check for required sections
            if 'instances:' not in content:
                self.add_error("Missing instances section in conf.yaml.example")
            else:
                self.add_info("Found instances section")
            
            # Check for documentation
            if '## @param' in content:
                self.add_info("Found parameter documentation")
            else:
                self.add_warning("No parameter documentation found")
        
        except Exception as e:
            self.add_error(f"Error reading conf.yaml.example: {e}")
        
        # Check spec.yaml
        spec_file = self.integration_path / 'assets' / 'configuration' / 'spec.yaml'
        
        if not spec_file.exists():
            self.add_warning("Missing spec.yaml file")
        else:
            try:
                with open(spec_file, 'r') as f:
                    spec = yaml.safe_load(f)
                
                if 'name' not in spec:
                    self.add_error("Missing name in spec.yaml")
                else:
                    self.add_info("Found spec.yaml configuration")
            
            except Exception as e:
                self.add_error(f"Error reading spec.yaml: {e}")
    
    def check_tests(self):
        """Check test files."""
        test_dir = self.integration_path / 'tests'
        
        if not test_dir.exists():
            self.add_error("Missing tests directory")
            return
        
        # Check for test files
        test_files = list(test_dir.glob('test_*.py'))
        if not test_files:
            self.add_warning("No test files found")
        else:
            self.add_info(f"Found {len(test_files)} test files")
        
        # Check for conftest.py
        conftest_file = test_dir / 'conftest.py'
        if not conftest_file.exists():
            self.add_warning("Missing conftest.py file")
        else:
            self.add_info("Found conftest.py file")
    
    def check_documentation(self):
        """Check documentation files."""
        # Check README.md
        readme_file = self.integration_path / 'README.md'
        
        if not readme_file.exists():
            self.add_error("Missing README.md file")
        else:
            try:
                with open(readme_file, 'r') as f:
                    content = f.read()
                
                # Check for required sections
                required_sections = ['## Overview', '## Setup', '## Data Collected']
                for section in required_sections:
                    if section not in content:
                        self.add_warning(f"Missing section in README: {section}")
                    else:
                        self.add_info(f"Found section: {section}")
            
            except Exception as e:
                self.add_error(f"Error reading README.md: {e}")
        
        # Check CHANGELOG.md
        changelog_file = self.integration_path / 'CHANGELOG.md'
        
        if not changelog_file.exists():
            self.add_warning("Missing CHANGELOG.md file")
        else:
            self.add_info("Found CHANGELOG.md file")
    
    def check_metadata(self):
        """Check metadata.csv file."""
        metadata_file = self.integration_path / 'metadata.csv'
        
        if not metadata_file.exists():
            self.add_warning("Missing metadata.csv file")
            return
        
        try:
            with open(metadata_file, 'r') as f:
                content = f.read()
            
            # Check for header
            if 'metric_name,metric_type' not in content:
                self.add_warning("Invalid metadata.csv format")
            else:
                self.add_info("Found metadata.csv file")
        
        except Exception as e:
            self.add_error(f"Error reading metadata.csv: {e}")
    
    def print_results(self):
        """Print validation results."""
        print("\nValidation Results:")
        print("=" * 50)
        
        if self.errors:
            print(f"\n❌ ERRORS ({len(self.errors)}):")
            for error in self.errors:
                print(f"  • {error}")
        
        if self.warnings:
            print(f"\n⚠️  WARNINGS ({len(self.warnings)}):")
            for warning in self.warnings:
                print(f"  • {warning}")
        
        if self.info:
            print(f"\n✅ INFO ({len(self.info)}):")
            for info in self.info:
                print(f"  • {info}")
        
        print("\n" + "=" * 50)
        
        if self.errors:
            print(f"❌ Validation failed with {len(self.errors)} errors")
            return False
        elif self.warnings:
            print(f"⚠️  Validation passed with {len(self.warnings)} warnings")
            return True
        else:
            print("✅ Validation passed with no issues")
            return True


def main():
    """Main function."""
    if len(sys.argv) != 2:
        print("Usage: python validate_integration.py <integration_path>")
        sys.exit(1)
    
    integration_path = sys.argv[1]
    validator = IntegrationValidator(integration_path)
    
    success = validator.validate()
    
    if not success:
        sys.exit(1)


if __name__ == '__main__':
    main()
