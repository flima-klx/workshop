# KLX Example - Spring Boot Hello World with Actuator

A simple Spring Boot application demonstrating a Hello World REST API with Spring Boot Actuator for monitoring and management.

## Prerequisites

- Java 17 or higher
- Maven 3.6 or higher

## Build the Application

```bash
mvn clean package
```

## Run the Application

### Option 1: Using Maven

```bash
mvn spring-boot:run
```

Or run the JAR file directly:

```bash
java -jar target/klx-example-1.0.0.jar
```

### Option 2: Using Docker

#### Method A: Build and run (multi-stage build)

This method compiles the application inside Docker and runs it:

```bash
# Build the Docker image
docker build -t klx-example:latest .

# Run the container with volume mapping for logs
docker run -p 8080:8080 -v $(pwd)/logs:/app/logs klx-example:latest

# Or run in detached mode
docker run -d -p 8080:8080 -v $(pwd)/logs:/app/logs --name klx-app klx-example:latest
```

#### Method B: Run pre-built JAR

This method uses a pre-built JAR file:

```bash
# First, build the JAR file
mvn clean package

# Build the Docker image
docker build -f Dockerfile.run -t klx-example:run .

# Run the container with volume mapping for logs
docker run -p 8080:8080 -v $(pwd)/logs:/app/logs klx-example:run

# Or run in detached mode
docker run -d -p 8080:8080 -v $(pwd)/logs:/app/logs --name klx-app klx-example:run
```

**Volume Mapping:**
- `-v $(pwd)/logs:/app/logs` maps the container's `/app/logs` directory to `./logs` on your host
- Logs will be persisted even if the container is removed
- You can access logs directly from your host filesystem

#### Docker Compose

The project includes a `docker-compose.yml` file for easy deployment:

```bash
# Start the application
docker compose up -d

# View logs
docker compose logs -f

# Stop the application
docker compose down
```

To rebuild and start:
```bash
docker compose up -d --build
```

### Accessing Logs

When running with volume mapping, logs are available at:
- **Host machine:** `./logs/application.log`
- **Inside container:** `/app/logs/application.log`

View logs in real-time:
```bash
# If using volume mapping
tail -f logs/application.log

# Or directly from container
docker logs -f klx-app
```

## Endpoints

### Application Endpoints

- **GET** `http://localhost:8080/api/` - Welcome message
- **GET** `http://localhost:8080/api/hello` - Hello World JSON response

### Actuator Endpoints

Spring Boot Actuator provides several endpoints to monitor and manage the application:

- **GET** `http://localhost:8080/actuator` - List of all available actuator endpoints
- **GET** `http://localhost:8080/actuator/health` - Application health status
- **GET** `http://localhost:8080/actuator/info` - Application information
- **GET** `http://localhost:8080/actuator/metrics` - Application metrics
- **GET** `http://localhost:8080/actuator/env` - Environment properties
- **GET** `http://localhost:8080/actuator/beans` - Spring beans information
- **GET** `http://localhost:8080/actuator/mappings` - Request mappings

## Testing

Example curl commands:

```bash
# Test Hello World endpoint
curl http://localhost:8080/api/hello

# Check application health
curl http://localhost:8080/actuator/health

# Get application info
curl http://localhost:8080/actuator/info

# List all actuator endpoints
curl http://localhost:8080/actuator
```

## Project Structure

```
klx-example/
├── pom.xml
├── README.md
├── docker-compose.yml          # Docker Compose configuration
├── Dockerfile                  # Multi-stage build (compile and run)
├── Dockerfile.run              # Run pre-built JAR
├── .dockerignore
├── .gitignore
└── src/
    └── main/
        ├── java/
        │   └── com/
        │       └── example/
        │           └── klx/
        │               ├── KlxApplication.java
        │               └── controller/
        │                   └── HelloController.java
        └── resources/
            └── application.properties
```

## Technologies Used

- Spring Boot 3.2.5
- Spring Web
- Spring Boot Actuator
- Maven
- Java 17
- Docker (optional)

## Docker Details

### Dockerfile (Multi-stage Build)
- **Stage 1 (Builder)**: Compiles the application using Maven inside a JDK image
- **Stage 2 (Runtime)**: Runs the application using a lightweight JRE image
- Includes health check using the Actuator endpoint
- Runs as non-root user for security
- Optimized layer caching for faster builds

### Dockerfile.run (Pre-built JAR)
- Requires JAR file to be built beforehand
- Uses lightweight JRE Alpine image
- Faster image build time (no compilation)
- Smaller image size

### Environment Variables
You can customize the JVM options when running the container:

```bash
docker run -p 8080:8080 -v $(pwd)/logs:/app/logs -e JAVA_OPTS="-Xmx1g -Xms512m" klx-example:latest
```

### Logging Configuration
- Logs are written to `/app/logs/application.log` inside the container
- Maximum log file size: 10MB
- Log retention: 30 days
- Total log size cap: 100MB
- Automatic log rotation enabled
- Map to host volume with `-v $(pwd)/logs:/app/logs` to persist logs
