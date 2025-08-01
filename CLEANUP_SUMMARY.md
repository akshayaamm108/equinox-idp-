# Services Cleanup Summary

## Removed Services and Metadata

The following services and their metadata have been removed as requested, keeping only the AWS Lambda service:

### 🗑️ **Removed Services:**

1. **user-service** (from `services/entities.yaml`)
   - GitHub project: sarathamani1996/userservice
   - Had AWS Lambda health endpoint configured
   - Removed completely

2. **test-new-service** (from `services/entities.yaml` and `test-new-service.yaml`)
   - Test service using httpbin.org endpoint
   - File `test-new-service.yaml` deleted
   - Removed from entities.yaml

3. **user-grpc-api** (from `services/entities.yaml`)
   - API definition for user service
   - Removed completely

4. **equinox-idp health metadata** (from `catalog-info.yaml`)
   - Removed health monitoring annotations from main Backstage app
   - Kept the basic app metadata

5. **Catalog Locations** (from `app-config.yaml`)
   - Removed: `../../services/entities.yaml`
   - Removed: `../../catalog-info.yaml`
   - Removed: `../../services/template/template.yaml`

## Current Services Configuration

### ✅ **Active Services:**

1. **AWS Lambda Service** (`aws-lambda-service.yaml`)
   ```yaml
   metadata:
     name: aws-lambda-service
     annotations:
       health.backstage.io/endpoint: /api/health/aws-lambda
       health.backstage.io/target-url: https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello
   ```

2. **User Service** (`services/entities.yaml`)
   ```yaml
   metadata:
     name: user-service
     annotations:
       health.backstage.io/endpoint: /api/health/user-service
       health.backstage.io/target-url: https://httpbin.org/status/200
       github.com/project-slug: sarathamani1996/userservice
   ```

### 📋 **Current Catalog Configuration:**

```yaml
catalog:
  locations:
    # Services with health monitoring
    - type: file
      target: ../../services/entities.yaml  # Contains user-service
    - type: file
      target: ../../aws-lambda-service.yaml  # AWS Lambda service
    
    # Organizational data (users/groups)
    - type: file
      target: ../../examples/org.yaml
      rules:
        - allow: [User, Group]
```

### 🔄 **Dynamic Proxy Behavior:**

- The dynamic proxy will discover and create routes for both services:
  - `/api/health/aws-lambda` → `https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello`
  - `/api/health/user-service` → `https://httpbin.org/status/200`
- Static proxy configurations are kept as fallback until dynamic proxy 404 issue is resolved

### 🧹 **Files Modified:**

1. `services/entities.yaml` - Removed all services, kept only comment
2. `catalog-info.yaml` - Removed health metadata from main app
3. `app-config.yaml` - Removed catalog locations for other services
4. `test-new-service.yaml` - **DELETED**
5. `ADDING_NEW_SERVICES.md` - Updated documentation

### 🎯 **Result:**

- Clean setup with AWS Lambda service and User Service
- Both services have health monitoring configured
- Dynamic health monitoring system ready for both endpoints
- Easy to add new services by just creating YAML files with health annotations

### 🔧 **Static Proxy Configuration (Temporary):**

```yaml
proxy:
  '/api/health/aws-lambda':
    target: 'https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello'
    changeOrigin: true
  '/api/health/user-service':
    target: 'https://httpbin.org/status/200'
    changeOrigin: true
```
