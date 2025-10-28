# Spring Boot 2.x to 3.x Upgrade Procedure

## Overview
This procedure outlines the steps required to upgrade a Spring Boot application from version 2.x to 3.x, including handling breaking changes and migration requirements.

## Pre-Upgrade Steps
1. **Backup the project** before starting the upgrade process
2. **Review changes** in Spring Boot 3.x release notes for breaking changes
3. **Check system requirements** - Spring Boot 3.x requires Java 17+

## Upgrade Steps

### 1. Update Parent POM Version
- In `pom.xml`, update Spring Boot parent version from 2.x to 3.0.0 or later
```xml
<parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.0.0</version>
    <relativePath/>
</parent>
```

### 2. Update Java Version
- Update Java version in `pom.xml` properties to 17 or higher:
```xml
<java.version>17</java.version>
```

### 3. Update Security Configuration
- Replace deprecated `WebSecurityConfigurerAdapter` with `SecurityFilterChain`
- Update security configuration to use the new method-based approach

### 4. Update Dependencies
- Remove explicit version specifications for Spring Boot managed dependencies (Jackson, SnakeYAML, etc.)
- Update Log4j or other logging dependencies to security-compliant versions if needed

### 5. Update Docker Configuration
- Update Dockerfile to use OpenJDK 17+ base image

### 6. Migrate Java EE to Jakarta EE
- Replace all `javax.*` imports with `jakarta.*` imports:
  - `javax.persistence.*` → `jakarta.persistence.*`
  - `javax.servlet.http.*` → `jakarta.servlet.http.*`
  - Other `javax.*` packages as needed

### 7. Test Build Compatibility
- Run `mvn clean compile` to check for compilation errors
- Address any remaining compatibility issues
- Run full build with `mvn clean package`

### 8. Run Tests
- Execute all unit and integration tests
- Verify application functionality after upgrade

## Post-Upgrade Verification
- Confirm application starts without errors
- Test all critical functionality
- Verify security configurations work as expected
- Check for any performance impacts

## Common Issues and Solutions
- **Compilation errors**: Usually due to javax → jakarta migration
- **Dependency conflicts**: Let Spring Boot manage dependency versions
- **Security configuration**: Use SecurityFilterChain instead of adapters
- **Database connectivity**: Verify JPA/Hibernate compatibility with new version