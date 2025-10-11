# Spring Boot Upgrade Procedure

## Overview
This procedure outlines the steps to upgrade a Spring Boot application from version 2.x to 3.x, addressing key compatibility changes and potential issues.

## Pre-Upgrade Analysis
1. **Check Current Version**: Verify the current Spring Boot version in the parent POM
2. **Java Version Compatibility**: Ensure Java 17+ is used (required for Spring Boot 3.x)
3. **Review Dependencies**: Check for dependencies that may not be compatible with Spring Boot 3.x

## Key Changes Required

### 1. Jakarta EE Migration
- Replace all `javax.*` imports with `jakarta.*`
- Update entity annotations from `javax.persistence.*` to `jakarta.persistence.*`

### 2. Spring Security Configuration
- Update SecurityConfig to use Lambda DSL syntax compatible with Spring Security 6.x
- Use `authorizeHttpRequests` instead of deprecated methods
- Update imports to use Spring Security 6.x compatible classes

### 3. Configuration Adjustments
- Review application.properties for deprecated properties
- Update any custom security configurations to match new Spring Security patterns

## Implementation Steps
1. Update Spring Boot version in parent POM to 3.0.0 or desired version
2. Verify and update Java version in properties to 17 or higher
3. Replace javax imports with jakarta imports throughout the codebase
4. Update Spring Security configuration to match Spring Boot 3.x requirements
5. Compile the application and fix any compilation errors
6. Run tests to ensure functionality remains intact
7. Perform a full build to verify the application works correctly

## Verification
- Execute Maven build to confirm successful compilation
- Run existing tests to validate functionality
- Check for any runtime errors or deprecated method usage warnings