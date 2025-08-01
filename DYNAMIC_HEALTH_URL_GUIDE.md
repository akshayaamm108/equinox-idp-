# Dynamic Health URL Configuration

## ❌ **DON'T Hardcode URLs in entities.yaml**

You're absolutely right! Hardcoding health metric URLs in `entities.yaml` is not maintainable or scalable. Instead, use **dynamic URL generation** based on service configuration and environment patterns.

## ✅ **Dynamic Health URL Solutions**

### **Option 1: Minimal Configuration + Dynamic Generation** (Recommended)

#### **In entities.yaml** (Minimal Config)
```yaml
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: aws-lambda-service
  tags:
    - aws
    - lambda
    - platform
  annotations:
    # Enable health monitoring
    backstage.io/health-enabled: 'true'
    
    # AWS-specific config for URL generation
    aws.backstage.io/api-id: '5x2yx164z5'
    aws.backstage.io/region: 'us-east-1'  
    aws.backstage.io/stage: 'dev'
    aws.backstage.io/health-path: '/hello'
spec:
  type: service
  lifecycle: production
```

#### **Dynamic URL Generation** (In Code)
```typescript
// Automatically generates:
// https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello
```

### **Option 2: Environment Pattern-Based Generation**

#### **Standard Services** (No Hardcoding)
```yaml
metadata:
  name: user-service
  tags:
    - platform
  annotations:
    backstage.io/health-enabled: 'true'
    service.backstage.io/dev-port: '3001'
spec:
  lifecycle: development
```

#### **Auto-Generated URLs:**
- **Development**: `http://localhost:3001/health`
- **Staging**: `https://staging-user-service.example.com/health`  
- **Production**: `https://user-service.example.com/health`

### **Option 3: Configuration-Based Registry**

#### **Service Registry** (In Code)
```typescript
// Register service configurations once
healthUrlProvider.registerService({
  name: 'payment-service',
  project: 'nuskin',
  customDomain: 'payments.nuskin.com',
  ports: {
    development: 3001,
    staging: 3002,
    production: 3003
  }
});
```

## 🎯 **How Dynamic URL Generation Works**

### **1. AWS Lambda Services**
```typescript
// Input: Service with AWS annotations
{
  tags: ['aws', 'lambda'],
  annotations: {
    'aws.backstage.io/api-id': '5x2yx164z5',
    'aws.backstage.io/region': 'us-east-1',
    'aws.backstage.io/stage': 'dev',
    'aws.backstage.io/health-path': '/hello'
  }
}

// Generated URL:
// https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello
```

### **2. Standard Microservices**
```typescript
// Input: Service with lifecycle
{
  name: 'user-service',
  spec: { lifecycle: 'development' },
  annotations: { 'service.backstage.io/dev-port': '3001' }
}

// Generated URLs:
// Dev: http://localhost:3001/health
// Staging: https://staging-user-service.example.com/health
// Prod: https://user-service.example.com/health
```

### **3. Custom Domain Services**
```typescript
// Input: Service with custom domain
{
  name: 'auth-service',
  annotations: {
    'service.backstage.io/custom-domain': 'auth.nuskin.com'
  }
}

// Generated URL:
// https://auth.nuskin.com/health
```

## 🔧 **Implementation Benefits**

### **✅ Maintainable**
- URLs generated from patterns, not hardcoded
- Change domain patterns in one place
- Easy environment management

### **✅ Scalable**  
- Add new services with minimal configuration
- Automatic URL generation for all environments
- Consistent patterns across projects

### **✅ Flexible**
- Support multiple service types (Lambda, containers, etc.)
- Custom domain configuration
- Environment-specific overrides

### **✅ Developer Friendly**
- Minimal YAML configuration required
- Clear patterns and conventions
- Automatic health endpoint generation

## 📊 **Configuration Examples**

### **AWS Lambda Service** (Minimal)
```yaml
metadata:
  name: payment-lambda
  tags: [aws, lambda]
  annotations:
    backstage.io/health-enabled: 'true'
    aws.backstage.io/api-id: 'abc123xyz'
    aws.backstage.io/region: 'us-west-2'
    aws.backstage.io/stage: 'prod'
```

### **Container Service** (Pattern-Based)
```yaml
metadata:
  name: user-service
  tags: [platform]
  annotations:
    backstage.io/health-enabled: 'true'
spec:
  lifecycle: development  # Auto-generates dev URLs
```

### **Custom Service** (Override)
```yaml
metadata:
  name: legacy-service
  annotations:
    backstage.io/health-enabled: 'true'
    service.backstage.io/custom-health-url: 'https://legacy.internal.com/status'
```

## 🚀 **Dynamic Health Card Behavior**

### **Smart URL Detection:**
1. **Check for explicit URL**: Use if provided
2. **AWS Lambda Detection**: Generate AWS API Gateway URL
3. **Environment Pattern**: Generate based on lifecycle
4. **Custom Domain**: Use custom domain patterns
5. **Fallback**: Default localhost development URL

### **Generated Health Config:**
```typescript
// For aws-lambda-service:
{
  endpoint: '/api/proxy/aws-lambda-service/health',
  targetUrl: 'https://5x2yx164z5.execute-api.us-east-1.amazonaws.com/dev/hello',
  refreshInterval: 30000,
  timeout: 5000
}
```

## 🎯 **Migration Strategy**

### **Phase 1: Add Dynamic Support**
- ✅ Implement dynamic URL generation
- ✅ Update health card to use dynamic detection
- ✅ Keep existing hardcoded URLs as fallback

### **Phase 2: Migrate Services**
- Convert hardcoded configurations to minimal config
- Add service type detection (AWS, container, etc.)
- Update entities.yaml to use patterns

### **Phase 3: Remove Hardcoding**
- Remove all hardcoded health URLs
- Use purely dynamic generation
- Maintain service registry for complex cases

## 🔮 **Advanced Features**

### **Service Discovery Integration**
```typescript
// Auto-discover service URLs from service mesh
healthUrlProvider.enableServiceDiscovery('consul', {
  endpoint: 'consul.internal.com:8500'
});
```

### **Multi-Region Support**
```typescript
// Generate URLs for multiple regions
generateHealthUrl('payment-service', 'production', {
  regions: ['us-east-1', 'us-west-2', 'eu-west-1']
});
```

### **Health Check Orchestration**
```typescript
// Check multiple endpoints for service health
{
  primary: 'https://service.com/health',
  readiness: 'https://service.com/ready', 
  liveness: 'https://service.com/alive'
}
```

## 📋 **Configuration Reference**

### **Supported Annotations:**
- `backstage.io/health-enabled`: Enable dynamic health monitoring
- `aws.backstage.io/api-id`: AWS API Gateway ID
- `aws.backstage.io/region`: AWS region
- `aws.backstage.io/stage`: API Gateway stage
- `aws.backstage.io/health-path`: Health check path
- `service.backstage.io/dev-port`: Development port
- `service.backstage.io/custom-domain`: Custom domain
- `service.backstage.io/health-path`: Custom health path

### **Auto-Generated Patterns:**
- **Development**: `http://localhost:{port}/health`
- **Staging**: `https://staging-{service}.{domain}/health`
- **Production**: `https://{service}.{domain}/health`
- **AWS Lambda**: `https://{apiId}.execute-api.{region}.amazonaws.com/{stage}{path}`

**Result**: Clean, maintainable, scalable health monitoring without hardcoded URLs! 🎉
