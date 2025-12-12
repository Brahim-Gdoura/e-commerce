#!/bin/bash

# E-Commerce Microservices Build Script
# This script builds all microservices including Eureka Server and Config Server

set -e

echo "========================================="
echo "Building E-Commerce Microservices"
echo "========================================="
echo ""

# Function to build a service
build_service() {
    local service_name=$1
    echo "Building $service_name..."
    cd "$service_name"
    mvn clean package -DskipTests
    cd ..
    echo "✓ $service_name built successfully"
    echo ""
}

# Build all services
echo "Step 1: Building Eureka Server..."
build_service "eureka-server"

echo "Step 2: Building Config Server..."
build_service "config-server"

echo "Step 3: Building API Gateway..."
build_service "api-gateway"

echo "Step 4: Building Product Service..."
build_service "product-service"

echo "Step 5: Building Inventory Service..."
build_service "inventory-service"

echo "Step 6: Building Order Service..."
build_service "order-service"

echo "Step 7: Building Notification Service..."
build_service "notification-service"

echo "========================================="
echo "All services built successfully!"
echo "========================================="
echo ""
echo "You can now run: docker-compose up --build"
echo ""
