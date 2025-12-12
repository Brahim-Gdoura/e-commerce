# Eureka Server and Config Server Setup Guide

This guide explains the integration of Eureka Server and Config Server into the E-Commerce microservices platform.

## Overview

### Eureka Server (Port 8761)

- **Purpose**: Service discovery and registration
- **Functionality**: All microservices register with Eureka, allowing dynamic service-to-service communication
- **Dashboard**: Access at http://localhost:8761

### Config Server (Port 8888)

- **Purpose**: Centralized configuration management
- **Functionality**: Provides configuration to all microservices from a central repository
- **Configuration Source**: `config-repo` directory

## What Was Integrated

### 1. Eureka Server

Created a new Spring Boot application with:

- Spring Cloud Netflix Eureka Server dependency
- Configured to run on port 8761
- Enabled with `@EnableEurekaServer` annotation

**Files Created:**

- `/eureka-server/pom.xml`
- `/eureka-server/src/main/java/com/programming/techie/eurekaserver/EurekaServerApplication.java`
- `/eureka-server/src/main/resources/application.properties`
- `/eureka-server/Dockerfile`

### 2. Config Server

Created a new Spring Boot application with:

- Spring Cloud Config Server dependency
- Spring Cloud Netflix Eureka Client (registers with Eureka)
- Configured to run on port 8888
- Reads configurations from `config-repo` directory

**Files Created:**

- `/config-server/pom.xml`
- `/config-server/src/main/java/com/programming/techie/configserver/ConfigServerApplication.java`
- `/config-server/src/main/resources/application.properties`
- `/config-server/Dockerfile`

### 3. Configuration Repository

Created a centralized configuration repository with files for all services:

- `/config-repo/application.properties` - Common configuration
- `/config-repo/api-gateway.properties` - API Gateway specific config
- `/config-repo/product-service.properties` - Product Service specific config
- `/config-repo/inventory-service.properties` - Inventory Service specific config
- `/config-repo/order-service.properties` - Order Service specific config
- `/config-repo/notification-service.properties` - Notification Service specific config

### 4. Microservices Updates

All microservices (product-service, inventory-service, order-service, notification-service, api-gateway) were updated with:

**Dependencies Added:**

- `spring-cloud-starter-netflix-eureka-client` - For service discovery

**Configuration Added:**

```properties
# Eureka Client Configuration
eureka.client.service-url.defaultZone=${EUREKA_CLIENT_SERVICE_URL_DEFAULTZONE:http://localhost:8761/eureka/}
eureka.instance.prefer-ip-address=true
```

### 5. Docker Compose Updates

Updated `docker-compose.yml` to:

- Add Eureka Server service with health checks
- Add Config Server service
- Add Eureka environment variables to all microservices
- Create a shared `microservices-network` for all services
- Set proper service dependencies

## How It Works

### Service Discovery Flow

1. **Eureka Server starts first** and waits for service registrations
2. **Config Server starts** and registers with Eureka
3. **All microservices start** and:
   - Register themselves with Eureka Server
   - Can optionally fetch configuration from Config Server
   - Discover other services via Eureka

### Configuration Management Flow

1. Config Server reads configuration files from `config-repo` directory
2. Microservices can request their configuration from Config Server using:
   ```
   http://config-server:8888/{service-name}/default
   ```
3. Configuration can be updated without rebuilding services

## Building and Running

### Option 1: Build All Services Locally

1. **Build Eureka Server:**

   ```bash
   cd eureka-server
   mvn clean package
   ```

2. **Build Config Server:**

   ```bash
   cd config-server
   mvn clean package
   ```

3. **Build all microservices:**

   ```bash
   cd api-gateway && mvn clean package && cd ..
   cd product-service && mvn clean package && cd ..
   cd inventory-service && mvn clean package && cd ..
   cd order-service && mvn clean package && cd ..
   cd notification-service && mvn clean package && cd ..
   ```

4. **Start all services with Docker Compose:**
   ```bash
   docker-compose up --build
   ```

### Option 2: Quick Start (Using Pre-built Images)

The existing microservices use pre-built Docker images. You only need to build Eureka and Config Server:

1. **Build new services:**

   ```bash
   cd eureka-server && mvn clean package && cd ..
   cd config-server && mvn clean package && cd ..
   ```

2. **Update docker-compose.yml** to use local builds:

   ```yaml
   eureka-server:
     build: ./eureka-server

   config-server:
     build: ./config-server
   ```

3. **Start services:**
   ```bash
   docker-compose up --build
   ```

## Verifying the Setup

### 1. Check Eureka Dashboard

Open http://localhost:8761 in your browser. You should see all registered services:

- CONFIG-SERVER
- API-GATEWAY
- PRODUCT-SERVICE
- INVENTORY-SERVICE
- ORDER-SERVICE
- NOTIFICATION-SERVICE

### 2. Check Config Server

Test config server endpoints:

```bash
# Get API Gateway configuration
curl http://localhost:8888/api-gateway/default

# Get Product Service configuration
curl http://localhost:8888/product-service/default
```

### 3. Check Service Registration

All services should show as "UP" in the Eureka dashboard within 30-60 seconds of starting.

## Configuration Priority

When using Config Server, configuration properties are resolved in this order (highest to lowest priority):

1. Service-specific properties file in config-repo (e.g., `product-service.properties`)
2. Common properties file in config-repo (`application.properties`)
3. Local `application.properties` in the service
4. Environment variables from Docker Compose

## Troubleshooting

### Services Not Registering with Eureka

- Check that `eureka.client.service-url.defaultZone` is correctly set
- Verify network connectivity between containers
- Check Eureka Server logs: `docker logs eureka-server`

### Config Server Not Starting

- Ensure `config-repo` directory exists and is mounted correctly
- Check Config Server logs: `docker logs config-server`

### Services Can't Fetch Configuration

- Verify Config Server is registered with Eureka
- Check that service name in Config Server matches `spring.application.name`
- Ensure config files are named correctly (e.g., `product-service.properties`)

## Benefits

### Eureka Server

- **Dynamic Service Discovery**: No need to hardcode service URLs
- **Load Balancing**: Client-side load balancing across service instances
- **Fault Tolerance**: Automatic removal of unhealthy service instances
- **Scalability**: Easy to add multiple instances of any service

### Config Server

- **Centralized Configuration**: Single source of truth for all configurations
- **Environment-Specific Config**: Different configs for dev, test, production
- **Dynamic Updates**: Update configuration without rebuilding services
- **Version Control**: Configuration can be versioned in Git

## Next Steps

1. **Enable Config Server Integration**: Update services to fetch configuration from Config Server on startup
2. **Add Spring Cloud Bus**: Enable dynamic configuration refresh without service restart
3. **Implement Client-Side Load Balancing**: Use Spring Cloud LoadBalancer for better distribution
4. **Add Security**: Secure Eureka Server and Config Server with authentication
5. **Production Deployment**: Configure Eureka Server clustering for high availability

## Additional Resources

- [Spring Cloud Netflix Documentation](https://spring.io/projects/spring-cloud-netflix)
- [Spring Cloud Config Documentation](https://spring.io/projects/spring-cloud-config)
- [Eureka Server Guide](https://cloud.spring.io/spring-cloud-netflix/reference/html/)
