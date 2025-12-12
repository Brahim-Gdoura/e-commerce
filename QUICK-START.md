# Quick Start Guide - Eureka & Config Server Integration

## Prerequisites

- Java 21
- Maven 3.9+
- Docker & Docker Compose
- Git

## Quick Start Steps

### 1. Build All Services

Run the build script:

```bash
./build-all.sh
```

Or build manually:

```bash
# Build Eureka Server
cd eureka-server && mvn clean package && cd ..

# Build Config Server
cd config-server && mvn clean package && cd ..

# Build other services (optional - they have pre-built images)
cd api-gateway && mvn clean package && cd ..
cd product-service && mvn clean package && cd ..
cd inventory-service && mvn clean package && cd ..
cd order-service && mvn clean package && cd ..
cd notification-service && mvn clean package && cd ..
```

### 2. Start All Services

```bash
docker-compose up --build
```

This will start:

- Eureka Server (http://localhost:8761)
- Config Server (http://localhost:8888)
- API Gateway (http://localhost:8080)
- Product Service (http://localhost:8081)
- Inventory Service (http://localhost:8082)
- Order Service (http://localhost:8083)
- Notification Service (http://localhost:8084)
- MongoDB, MySQL, Kafka, Zookeeper, and Kafka UI

### 3. Verify Services

**Check Eureka Dashboard:**

```bash
open http://localhost:8761
```

You should see all services registered (may take 30-60 seconds)

**Check Config Server:**

```bash
curl http://localhost:8888/product-service/default
```

**Check API Gateway:**

```bash
curl http://localhost:8080/actuator/health
```

### 4. Test the Application

**View Swagger UI:**

- http://localhost:8080/swagger-ui.html (via API Gateway)
- http://localhost:8081/swagger-ui.html (Product Service)
- http://localhost:8083/swagger-ui.html (Order Service)

**Create a Product:**

```bash
curl -X POST http://localhost:8080/api/product \
  -H "Content-Type: application/json" \
  -d '{
    "name": "iPhone 15",
    "description": "Latest iPhone",
    "price": 999.99
  }'
```

## Service Startup Order

Docker Compose handles the startup order automatically:

1. Eureka Server (with health check)
2. Config Server (depends on Eureka)
3. Databases (MongoDB, MySQL)
4. Kafka Infrastructure (Zookeeper, Broker, Schema Registry)
5. Microservices (depend on Eureka and databases)
6. API Gateway (depends on all microservices)

## Stopping Services

```bash
# Stop all services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v
```

## Logs

**View all logs:**

```bash
docker-compose logs -f
```

**View specific service logs:**

```bash
docker-compose logs -f eureka-server
docker-compose logs -f config-server
docker-compose logs -f api-gateway
```

## Troubleshooting

**Services not registering with Eureka:**

- Wait 30-60 seconds for registration
- Check Eureka Server logs: `docker logs eureka-server`
- Verify network: `docker network ls`

**Build failures:**

- Ensure Java 21 is installed: `java -version`
- Clean Maven cache: `mvn clean`
- Check for port conflicts: `netstat -an | grep LISTEN`

**Docker issues:**

- Restart Docker Desktop
- Clean Docker resources: `docker system prune -a`
- Check disk space: `df -h`

## Configuration Files

All configuration files are in `/config-repo`:

- `application.properties` - Common config for all services
- `api-gateway.properties` - API Gateway specific
- `product-service.properties` - Product Service specific
- `inventory-service.properties` - Inventory Service specific
- `order-service.properties` - Order Service specific
- `notification-service.properties` - Notification Service specific

To modify configuration:

1. Edit files in `/config-repo`
2. Restart services: `docker-compose restart <service-name>`

## Next Steps

1. ✅ Eureka Server integrated
2. ✅ Config Server integrated
3. ✅ All services register with Eureka
4. ✅ Centralized configuration repository created
5. 🔲 Enable dynamic config refresh with Spring Cloud Bus
6. 🔲 Add API Gateway routing via Eureka service names
7. 🔲 Implement client-side load balancing
8. 🔲 Add security to Eureka and Config Server

## Useful Commands

```bash
# Build only Eureka and Config Server
cd eureka-server && mvn clean package && cd ..
cd config-server && mvn clean package && cd ..

# Start only infrastructure services
docker-compose up -d eureka-server config-server

# Scale a service (e.g., product-service)
docker-compose up -d --scale product-service=3

# Check service health
curl http://localhost:8761/actuator/health  # Eureka
curl http://localhost:8888/actuator/health  # Config Server
curl http://localhost:8080/actuator/health  # API Gateway
```

## Architecture Diagram

```
┌─────────────────────────────────────────────────┐
│              Client Applications                 │
└─────────────────┬───────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────┐
│          API Gateway (8080)                      │
│  - Request routing                               │
│  - Load balancing                                │
│  - Circuit breaker                               │
└──────────┬──────────────────────────────────────┘
           │
           │ Registers with & discovers via
           ▼
┌─────────────────────────────────────────────────┐
│         Eureka Server (8761)                     │
│  - Service registry                              │
│  - Service discovery                             │
└─────────────────────────────────────────────────┘
           ▲
           │ All services register
           │
┌──────────┴──────────┬───────────┬────────────┐
│                     │           │            │
▼                     ▼           ▼            ▼
┌─────────┐  ┌──────────┐  ┌─────────┐  ┌──────────┐
│ Product │  │Inventory │  │  Order  │  │Notification│
│ Service │  │ Service  │  │ Service │  │  Service   │
│ (8081)  │  │  (8082)  │  │ (8083)  │  │  (8084)    │
└─────────┘  └──────────┘  └─────────┘  └──────────┘

                     ▲
                     │ Fetches config from
                     │
           ┌─────────────────────┐
           │  Config Server      │
           │     (8888)          │
           │  - Centralized      │
           │    configuration    │
           └─────────────────────┘
```

## Success Indicators

✅ Eureka Dashboard shows all services  
✅ Config Server returns configuration  
✅ Services can communicate via service names  
✅ API Gateway routes requests successfully  
✅ All health checks pass
