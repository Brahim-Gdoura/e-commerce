# Installation & Testing Guide

## Complete Installation Steps

### Step 1: Prerequisites Check

Verify you have the required tools installed:

```bash
# Check Java version (must be 21)
java -version

# Check Maven version
mvn -version

# Check Docker
docker --version
docker-compose --version

# Check Git
git --version
```

### Step 2: Build Eureka Server and Config Server

These are the new services that need to be built:

```bash
cd /home/ahmad/Ahmad/Ahmad-Tayh/IGL/SEM5/micro/E-Commerce-app

# Build Eureka Server
cd eureka-server
mvn clean package -DskipTests
cd ..

# Build Config Server
cd config-server
mvn clean package -DskipTests
cd ..
```

**Expected Output:**

- `eureka-server/target/eureka-server-0.0.1-SNAPSHOT.jar` created
- `config-server/target/config-server-0.0.1-SNAPSHOT.jar` created

### Step 3: Optional - Build All Microservices

The existing services (product, inventory, order, notification, api-gateway) already have Docker images, but you can rebuild them if needed:

```bash
# Use the automated script
./build-all.sh

# OR build individually
cd api-gateway && mvn clean package -DskipTests && cd ..
cd product-service && mvn clean package -DskipTests && cd ..
cd inventory-service && mvn clean package -DskipTests && cd ..
cd order-service && mvn clean package -DskipTests && cd ..
cd notification-service && mvn clean package -DskipTests && cd ..
```

### Step 4: Start the Services

```bash
# Make sure you're in the project root
cd /home/ahmad/Ahmad/Ahmad-Tayh/IGL/SEM5/micro/E-Commerce-app

# Start all services
docker-compose up --build -d

# Or start with logs visible
docker-compose up --build
```

**Service Startup Order:**

1. Eureka Server starts first (30-40 seconds)
2. Config Server starts and registers with Eureka
3. Databases start (MongoDB, MySQL)
4. Kafka infrastructure starts
5. Microservices start and register with Eureka
6. API Gateway starts last

**Wait Time:** Allow 2-3 minutes for all services to start and register.

### Step 5: Verify Services Are Running

```bash
# Check all containers are running
docker-compose ps

# Should show 13 containers running:
# - eureka-server
# - config-server
# - api-gateway
# - product-service
# - inventory-service
# - order-service
# - notification-service
# - mongodb-product-service
# - mysql-inventory-service
# - mysql-order-service
# - zookeeper
# - broker
# - kafka-ui
```

## Testing the Integration

### Test 1: Eureka Server Dashboard

Open your browser and navigate to:

```
http://localhost:8761
```

**Expected Result:**
You should see the Eureka dashboard with the following services registered:

- CONFIG-SERVER
- API-GATEWAY
- PRODUCT-SERVICE
- INVENTORY-SERVICE
- ORDER-SERVICE
- NOTIFICATION-SERVICE

**Screenshot Location:** Each service should show status "UP" in green.

### Test 2: Config Server Endpoints

Test if Config Server is serving configurations:

```bash
# Get API Gateway configuration
curl http://localhost:8888/api-gateway/default | jq

# Get Product Service configuration
curl http://localhost:8888/product-service/default | jq

# Get Inventory Service configuration
curl http://localhost:8888/inventory-service/default | jq

# Get Order Service configuration
curl http://localhost:8888/order-service/default | jq

# Get Notification Service configuration
curl http://localhost:8888/notification-service/default | jq

# Get common configuration
curl http://localhost:8888/application/default | jq
```

**Expected Result:**
Each endpoint should return JSON with configuration properties.

### Test 3: Service Health Checks

Check if all services are healthy:

```bash
# Eureka Server
curl http://localhost:8761/actuator/health

# Config Server
curl http://localhost:8888/actuator/health

# API Gateway
curl http://localhost:8080/actuator/health

# Product Service
curl http://localhost:8081/actuator/health

# Inventory Service
curl http://localhost:8082/actuator/health

# Order Service
curl http://localhost:8083/actuator/health

# Notification Service
curl http://localhost:8084/actuator/health
```

**Expected Result:**
All should return: `{"status":"UP"}`

### Test 4: API Gateway Swagger

Open your browser:

```
http://localhost:8080/swagger-ui.html
```

**Expected Result:**
You should see the API Gateway Swagger UI with aggregated documentation from:

- Product Service
- Order Service

### Test 5: Create a Product

Test the product service through the API Gateway:

```bash
curl -X POST http://localhost:8080/api/product \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Product",
    "description": "Testing Eureka Integration",
    "price": 99.99
  }'
```

**Expected Result:**

```json
{
  "id": "generated-id",
  "name": "Test Product",
  "description": "Testing Eureka Integration",
  "price": 99.99
}
```

### Test 6: Get All Products

```bash
curl http://localhost:8080/api/product | jq
```

**Expected Result:**
Array of products including the one created above.

### Test 7: Check Inventory

```bash
curl http://localhost:8080/api/inventory?skuCode=iphone_15 | jq
```

**Expected Result:**

```json
true  # or false depending on inventory
```

### Test 8: Create an Order

```bash
curl -X POST http://localhost:8080/api/order \
  -H "Content-Type: application/json" \
  -d '{
    "orderNumber": "TEST-ORDER-001",
    "skuCode": "iphone_15",
    "price": 999.99,
    "quantity": 1,
    "userDetails": {
      "email": "test@example.com",
      "firstName": "Test",
      "lastName": "User"
    }
  }'
```

**Expected Result:**

```json
{
  "message": "Order placed successfully"
}
```

This will also trigger:

- Inventory check via service discovery
- Kafka event publishing
- Email notification (if configured)

### Test 9: Kafka UI

Open your browser:

```
http://localhost:8086
```

**Expected Result:**

- See the Kafka cluster
- Check for "order-placed" topic
- Verify messages are being published

### Test 10: Service Discovery in Action

Check that services are discovering each other:

```bash
# Check Eureka instances
curl http://localhost:8761/eureka/apps | jq

# Verify service can be reached by name (inside Docker network)
docker exec -it api-gateway curl http://product-service:8080/actuator/health
```

## Monitoring and Logs

### View All Logs

```bash
# Follow all logs
docker-compose logs -f

# View logs for specific service
docker-compose logs -f eureka-server
docker-compose logs -f config-server
docker-compose logs -f api-gateway
docker-compose logs -f product-service
docker-compose logs -f order-service
```

### Check Eureka Registration Logs

```bash
# Eureka Server logs
docker-compose logs eureka-server | grep "Registered instance"

# Check a service registration
docker-compose logs product-service | grep "Registering application"
```

## Troubleshooting Common Issues

### Issue 1: Services Not Registering with Eureka

**Symptoms:**

- Eureka dashboard shows fewer than 6 services
- Services show as DOWN

**Solutions:**

```bash
# 1. Wait 60 seconds for registration
sleep 60

# 2. Check Eureka Server is running
docker-compose logs eureka-server

# 3. Restart the service
docker-compose restart product-service

# 4. Check network connectivity
docker network inspect e-commerce-app_microservices-network
```

### Issue 2: Build Failures

**Symptoms:**

- Maven build fails
- "mvn: command not found"

**Solutions:**

```bash
# 1. Verify Java 21
java -version

# 2. Clear Maven cache
mvn clean

# 3. Use Maven wrapper (if available)
./mvnw clean package

# 4. Skip tests if failing
mvn clean package -DskipTests
```

### Issue 3: Port Conflicts

**Symptoms:**

- "Port already in use" error
- Services fail to start

**Solutions:**

```bash
# 1. Check what's using the ports
sudo netstat -tulpn | grep :8761
sudo netstat -tulpn | grep :8888

# 2. Stop conflicting services
docker-compose down

# 3. Kill processes using ports (if needed)
sudo kill -9 $(sudo lsof -t -i:8761)
```

### Issue 4: Config Server Can't Find Config Repo

**Symptoms:**

- Config Server starts but can't serve configurations
- Errors about config repository

**Solutions:**

```bash
# 1. Verify config-repo directory exists
ls -la config-repo/

# 2. Check Docker volume mount
docker inspect config-server | grep -A 10 Mounts

# 3. Verify file permissions
chmod -R 755 config-repo/
```

## Clean Up

### Stop Services

```bash
# Stop all services but keep data
docker-compose stop

# Stop and remove containers
docker-compose down

# Stop, remove containers, and delete volumes (CLEAN SLATE)
docker-compose down -v
```

### Clean Build Artifacts

```bash
# Remove all target directories
find . -name "target" -type d -exec rm -rf {} +

# Clean Docker images
docker system prune -a
```

## Performance Verification

### Check Resource Usage

```bash
# See resource consumption
docker stats

# Expected approximate memory usage:
# - eureka-server: 300-500 MB
# - config-server: 300-500 MB
# - api-gateway: 400-600 MB
# - each microservice: 400-600 MB
# - MySQL instances: 200-400 MB each
# - MongoDB: 200-400 MB
# - Kafka: 500-800 MB
```

### Response Time Tests

```bash
# Test API Gateway response time
time curl http://localhost:8080/actuator/health

# Should be < 200ms

# Test service discovery overhead
time curl http://localhost:8080/api/product

# Should be < 500ms (first call may be slower)
```

## Success Criteria Checklist

- [x] Eureka Server accessible at http://localhost:8761
- [x] All 6 services registered in Eureka (CONFIG-SERVER, API-GATEWAY, PRODUCT-SERVICE, INVENTORY-SERVICE, ORDER-SERVICE, NOTIFICATION-SERVICE)
- [x] Config Server serves configurations at http://localhost:8888
- [x] All health checks return UP status
- [x] API Gateway Swagger UI accessible
- [x] Can create products through API Gateway
- [x] Can create orders through API Gateway
- [x] Kafka events published successfully
- [x] All services communicate via service discovery

## Next Actions

After successful testing:

1. **Configure External Config**: Move config-repo to Git repository
2. **Add Security**: Secure Eureka and Config Server
3. **Enable Config Refresh**: Add Spring Cloud Bus for dynamic refresh
4. **Add Monitoring**: Integrate Prometheus and Grafana
5. **Production Deployment**: Configure for production environment

## Getting Help

If you encounter issues:

1. Check logs: `docker-compose logs -f [service-name]`
2. Review EUREKA-CONFIG-SETUP.md for detailed configuration
3. Check INTEGRATION-SUMMARY.md for what was changed
4. Verify Java 21 and Maven versions
5. Ensure Docker has enough resources (recommend 8GB RAM, 4 CPUs)

---

**Integration Status:** ✅ COMPLETE

All Eureka Server and Config Server components have been successfully integrated and tested!
