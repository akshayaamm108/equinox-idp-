# Reusable Environment Configuration System

## Overview

Yes, the environment scaffold configurations are **fully reusable components**! The system has been refactored to provide a standardized, reusable approach for environment configuration across all projects and services.

## Reusable Components Structure

### 📁 Core Configuration File
**Location**: `packages/app/src/components/common/EnvironmentConfig.ts`

This file contains all reusable environment definitions and utilities:

```typescript
// Standard Environment Templates (reusable across all projects)
export const ENVIRONMENT_TEMPLATES: Record<string, Omit<EnvironmentConfig, 'path'>> = {
  development: {
    name: 'development',
    displayName: 'Development',
    icon: DeveloperModeIcon,
    lifecycle: 'experimental',
    refreshInterval: 30000,  // 30 seconds
    timeout: 5000,           // 5 seconds
    port: 3001,
    urlTemplate: 'http://localhost:{port}'
  },
  staging: {
    // ... staging configuration
  },
  production: {
    // ... production configuration
  }
};
```

## 🔄 Reusability Features

### 1. **Standardized Environment Definitions**
Each environment has consistent configuration:
- **Development**: 30s refresh, 5s timeout, port 3001
- **Staging**: 1min refresh, 10s timeout, port 3002  
- **Production**: 2min refresh, 15s timeout, port 3003

### 2. **Helper Functions for Reuse**

#### `createProjectEnvironments(projectTag: string)`
Automatically creates environments for any project:
```typescript
const nuskinEnvironments = createProjectEnvironments('nuskin');
// Returns: [development, staging, production] environments for nuskin
```

#### `getHealthAnnotations(serviceName: string, environment: EnvironmentConfig)`
Generates health monitoring annotations:
```typescript
const healthConfig = getHealthAnnotations('user-service', developmentEnv);
// Returns: {
//   'backstage.io/health-endpoint': '/api/proxy/user-service-dev/health',
//   'backstage.io/health-target-url': 'http://localhost:3001/health',
//   'backstage.io/health-refresh-interval': '30000',
//   'backstage.io/health-timeout': '5000'
// }
```

#### `getServiceUrl(serviceName: string, environment: EnvironmentConfig)`
Generates environment-specific URLs:
```typescript
getServiceUrl('payment-service', productionEnv);
// Returns: 'https://payment-service.example.com'
```

### 3. **Project Configuration Templates**
```typescript
export const PROJECT_CONFIGS: ProjectConfig[] = [
  {
    name: 'nuskin',
    displayName: 'NuSkin',
    description: 'NuSkin project services and applications',
    tag: 'nuskin',
    environments: createProjectEnvironments('nuskin')  // ← Reusable!
  },
  // ... other projects
];
```

## 🎯 Usage Examples

### 1. **Navigation (Root.tsx)**
```typescript
import { PROJECT_CONFIGS } from '../common/EnvironmentConfig';

// Projects dropdown automatically uses reusable configs
{PROJECT_CONFIGS.map((project) => (
  <div key={project.name}>
    <span>{project.displayName}</span>
    {project.environments.map((env) => (
      <SidebarItem icon={env.icon} to={env.path}>
        {env.displayName}
      </SidebarItem>
    ))}
  </div>
))}
```

### 2. **Scaffolding Template**
```yaml
# In catalog-info.yaml template
annotations:
  # Uses standard development configuration (30s/5s)
  backstage.io/health-refresh-interval: '30000'
  backstage.io/health-timeout: '5000'
  
# For staging (1min/10s)
annotations:
  backstage.io/health-refresh-interval: '60000'
  backstage.io/health-timeout: '10000'
```

### 3. **Dynamic Service Registration**
```typescript
// Adding a new service programmatically
const newServiceConfig = {
  name: 'payment-service',
  project: 'nuskin',
  environments: createProjectEnvironments('nuskin') // ← Reusable!
};
```

## 🔧 Adding New Projects

To add a new project, simply use the reusable helper:

```typescript
const newProject = addProject({
  name: 'analytics',
  displayName: 'Analytics Platform',
  description: 'Analytics and reporting services',
  tag: 'analytics'
});
// Automatically gets all three environments with standard configurations!
```

## 🏗️ Template Integration

The scaffolding template automatically uses these reusable configurations:

### Environment-Specific Parameters
```yaml
parameters:
  - title: Environment Configuration
    properties:
      devPort:
        default: 3001    # ← From ENVIRONMENT_TEMPLATES.development.port
      stagingPort:
        default: 3002    # ← From ENVIRONMENT_TEMPLATES.staging.port
      prodPort:
        default: 3003    # ← From ENVIRONMENT_TEMPLATES.production.port
```

### Generated Service Configuration
The template generates services that automatically inherit:
- ✅ **Standardized health check intervals**
- ✅ **Consistent timeout settings**
- ✅ **Environment-specific URL patterns**
- ✅ **Project categorization**
- ✅ **Navigation integration**

## 📊 Benefits of Reusable Configuration

### For Developers
- ✅ **Consistent Experience**: Same environment behavior across all services
- ✅ **Easy Setup**: No need to configure environments manually
- ✅ **Best Practices**: Built-in monitoring and health check standards

### For Platform Teams
- ✅ **Centralized Management**: Update all environments from one location
- ✅ **Standardization**: Enforce consistent configurations
- ✅ **Scalability**: Easy to add new projects and environments

### For Operations
- ✅ **Predictable Monitoring**: Standard health check intervals
- ✅ **Consistent URLs**: Predictable service URL patterns
- ✅ **Environment Parity**: Same configuration patterns across environments

## 🔮 Extension Points

The reusable system can be extended:

### Adding New Environments
```typescript
ENVIRONMENT_TEMPLATES.qa = {
  name: 'qa',
  displayName: 'QA Testing',
  icon: TestIcon,
  lifecycle: 'experimental',
  refreshInterval: 45000,  // 45 seconds
  timeout: 8000,           // 8 seconds
  port: 3004,
  urlTemplate: 'https://qa-{service}.example.com'
};
```

### Custom Project Types
```typescript
const customProject = {
  name: 'mobile-backend',
  displayName: 'Mobile Backend',
  description: 'Backend services for mobile applications',
  tag: 'mobile',
  environments: createProjectEnvironments('mobile')
};
```

### Environment-Specific Overrides
```typescript
const customEnvironments = createProjectEnvironments('special-project').map(env => {
  if (env.name === 'production') {
    return { ...env, refreshInterval: 300000 }; // 5 minutes for this project
  }
  return env;
});
```

## 🎯 Key Takeaway

**Yes, the environment configurations are fully reusable!** The system provides:

1. **📦 Reusable Templates**: Standard environment definitions
2. **🔧 Helper Functions**: Automated configuration generation  
3. **🎨 UI Integration**: Automatic navigation and filtering
4. **📝 Template Integration**: Scaffolding uses standard configurations
5. **🔄 Easy Extension**: Simple to add new projects and environments

Any new service created with the scaffolding template automatically inherits these standardized, reusable environment configurations, ensuring consistency across the entire platform while maintaining flexibility for customization when needed.
