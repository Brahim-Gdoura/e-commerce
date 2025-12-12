# E-Commerce Microservices Configuration Repository

This directory contains centralized configuration files for all microservices.

## Structure

Each service has its own configuration file:

- `api-gateway.properties` - API Gateway configuration
- `product-service.properties` - Product Service configuration
- `inventory-service.properties` - Inventory Service configuration
- `order-service.properties` - Order Service configuration
- `notification-service.properties` - Notification Service configuration
- `application.properties` - Common configuration for all services

## Usage

The Config Server reads these files and provides them to the microservices at runtime.
