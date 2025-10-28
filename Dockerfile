FROM openjdk:17-jre-slim

WORKDIR /app

# Copy the jar file
COPY target/vulnerable-spring-app-1.0.0.jar app.jar

# Expose port
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]