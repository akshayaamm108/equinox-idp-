# Full Migration to Dynamic Health Monitoring

This document summarizes the complete migration from hardcoded health URLs to a fully dynamic, metadata-driven health monitoring system in Backstage.

## Summary of Changes

### 1. Updated AWS Lambda Service Configuration

**File**: `aws-lambda-service.yaml`

**Before** (hardcoded):
```yaml
annotations:
  health.backstage.io/endpoint: /api/health/aws-lambda
  health.backstage.io/target-url: https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello
```

**After** (dynamic):
```yaml
tags:
  - lambda
  - aws
annotations:
  backstage.io/health-enabled: 'true'
  aws.backstage.io/api-id: '5x2yx164z5'
  aws.backstage.io/region: 'us-east-1'
  aws.backstage.io/stage: 'dev'
  aws.backstage.io/health-path: '/hello'
```

### 2. Updated All Services in entities.yaml

**Before** (semi-hardcoded):
```yaml
annotations:
  backstage.io/health-endpoint: '/api/proxy/service-name/health'
  backstage.io/health-target-url: 'http://localhost:3001/health'
```

**After** (dynamic):
```yaml
annotations:
  backstage.io/health-enabled: 'true'
  service.backstage.io/dev-port: '3001'  # Only when overriding default
```

### 3. Removed Static Proxy Configuration

**File**: `app-config.yaml`

Removed the entire static `proxy:` section since all health endpoints are now handled dynamically by the `dynamic-health-proxy` backend module.

## How the Dynamic System Works

### 1. URL Generation Logic

The `DynamicHealthStatusCard` component in `EntityPage.tsx` generates URLs dynamically based on entity metadata:

#### For AWS Lambda Services:
- **Detection**: Services with `lambda` or `aws` tags
- **Endpoint**: `/api/proxy/{entity-name}/health`
- **Target URL**: `https://{api-id}.execute-api.{region}.amazonaws.com/{stage}{health-path}`
- **Example**: 
  - Endpoint: `/api/proxy/aws-lambda-service/health`
  - Target: `https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello`

#### For Standard Services:
- **Development**: `http://localhost:{dev-port}/health`
- **Staging**: `https://staging-{service-name}.example.com/health`
- **Production**: `https://{service-name}.example.com/health`

### 2. Backend Proxy Registration

The `dynamic-health-proxy` backend module:
1. Periodically scans the catalog for entities with health monitoring enabled
2. Auto-creates proxy routes based on the generated configuration
3. Manages the proxy routes without requiring manual configuration

## Benefits of the Dynamic System

### 1. Zero Configuration for New Services

Simply add to any service:
```yaml
annotations:
  backstage.io/health-enabled: 'true'
```

### 2. Environment-Aware URL Generation

URLs are automatically generated based on:
- Service lifecycle (development/staging/production)
- Service type (standard microservice vs AWS Lambda)
- Custom port configurations

### 3. No More Hardcoded URLs

The system completely eliminates hardcoded health URLs. All URLs are generated from metadata patterns and environment-specific configurations.

### 4. AWS Lambda Support

Special handling for AWS Lambda services with automatic URL generation from AWS-specific metadata.

## Migration Verification

### Current URL Generation for AWS Lambda Service:

1. **Entity**: `aws-lambda-service`
2. **Tags**: `[lambda, aws]`
3. **Metadata**:
   - `aws.backstage.io/api-id: '5x2yx164z5'`
   - `aws.backstage.io/region: 'us-east-1'`
   - `aws.backstage.io/stage: 'dev'`
   - `aws.backstage.io/health-path: '/hello'`

4. **Generated URLs**:
   - **Health Endpoint**: `/api/proxy/aws-lambda-service/health`
   - **Target URL**: `https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello`

### Verification Steps:

1. ✅ AWS Lambda service now uses dynamic metadata-driven configuration
2. ✅ All services in entities.yaml migrated to dynamic system
3. ✅ Static proxy configuration removed from app-config.yaml
4. ✅ Health cards use DynamicHealthStatusCard with dynamic URL generation
5. ✅ Backend dynamic-health-proxy module handles all proxy routing

## Result

The Backstage health monitoring system is now **fully metadata-driven and dynamic**. No hardcoded URLs remain in the system. Health checks for any service are configured via YAML annotations only, with automatic URL generation based on service type and environment.

### For AWS Lambda:
- The health card now checks the dynamically generated endpoint: `/api/proxy/aws-lambda-service/health`
- This endpoint proxies to the dynamically generated target: `https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello`
- The URL is NOT hardcoded anywhere in the system - it's generated from the AWS metadata

### For Standard Services:
- Health endpoints and target URLs are generated based on lifecycle and service configuration
- No manual proxy configuration required

The system is now truly dynamic and metadata-driven as requested.
