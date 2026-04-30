# Multi-stage Dockerfile to compile and run the application
# This Dockerfile builds the application from source and runs it

# Stage 1: Build
FROM eclipse-temurin:17-jdk-alpine AS builder

# Set working directory
WORKDIR /build

# Install Maven
RUN apk add --no-cache maven

# Copy Maven configuration first for better caching
COPY pom.xml .

# Download dependencies (this layer will be cached if pom.xml doesn't change)
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src

# Build the application
RUN mvn clean package -DskipTests -B

# Stage 2: Runtime
FROM eclipse-temurin:17-jre-alpine

# Set working directory
WORKDIR /app

# Copy JAR from builder stage
COPY --from=builder /build/target/klx-example-1.0.0.jar app.jar

# Create logs directory and set permissions
RUN mkdir -p /app/logs && \
    addgroup -S spring && adduser -S spring -G spring && \
    chown -R spring:spring /app

# Expose the application port
EXPOSE 8080

# Define volume for logs
VOLUME ["/app/logs"]

# Create entrypoint script
RUN echo '#!/bin/sh' > /app/entrypoint.sh && \
    echo 'chown -R spring:spring /app/logs 2>/dev/null || true' >> /app/entrypoint.sh && \
    echo 'exec su-exec spring:spring java $JAVA_OPTS -jar /app/app.jar' >> /app/entrypoint.sh && \
    chmod +x /app/entrypoint.sh

# Install su-exec for better user switching
USER root
RUN apk add --no-cache su-exec

# Set JVM options for containerized environment
ENV JAVA_OPTS="-Xmx512m -Xms256m"

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/actuator/health || exit 1

# Run the application via entrypoint script
ENTRYPOINT ["/app/entrypoint.sh"]
