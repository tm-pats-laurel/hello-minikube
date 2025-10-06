# Nginx Reverse Proxy Integration

This document explains the Nginx integration and its benefits.

## 🎯 What Was Added

An **Nginx reverse proxy** has been integrated into the application stack, sitting in front of both the backend (FastAPI) and frontend (Next.js) services.

## 🏗️ Architecture Before vs After

### Before (Without Nginx)

```
External Traffic
      ↓
Frontend :3000 (NodePort 30080)
      ↓
Backend :8000 (ClusterIP)
```

Problems:
- Frontend exposed directly to the internet
- No unified entry point
- No load balancing
- Backend API requires knowledge of internal routing

### After (With Nginx)

```
External Traffic
      ↓
Nginx :80 (NodePort 30080)
   ├──→ /api/*     → Backend :8000
   ├──→ /docs      → Backend :8000
   └──→ /*         → Frontend :3000
```

Benefits:
- **Single entry point** for all traffic
- **Unified routing** through one service
- **Load balancing** ready (2 nginx replicas)
- **Better security** (frontend/backend not directly exposed)
- **Easier SSL/TLS** termination
- **Better monitoring** (all traffic through one point)

## 📁 New Files Created

### 1. Nginx Configuration

**`nginx/nginx.conf`** - Main nginx configuration
- HTTP server listening on port 80
- Upstream definitions for backend and frontend
- Routing rules for API and frontend paths
- Gzip compression enabled
- Health check endpoint

**`nginx/Dockerfile`** - Nginx container image
- Based on Alpine Linux (lightweight)
- Runs as non-root user
- Includes health checks
- Custom configuration

**`nginx/README.md`** - Nginx documentation
- Detailed configuration guide
- Customization examples
- Troubleshooting tips

### 2. Kubernetes Manifests

**`k8s/nginx-deployment.yaml`** - Nginx Kubernetes resources
- ConfigMap with nginx.conf
- Deployment with 2 replicas
- NodePort Service on port 30080
- Health probes (liveness and readiness)
- Resource limits (128Mi-256Mi RAM, 100m-200m CPU)

## 🔄 Changes to Existing Files

### compose.yml
- Added `nginx` service
- Changed frontend and backend from `ports` to `expose` (no longer directly accessible)
- Nginx is now the only service with exposed ports (80:80)
- Added nginx health check

### k8s/frontend-deployment.yaml
- Changed Service type from `NodePort` to `ClusterIP`
- Removed `nodePort: 30080` (now on nginx service)
- Frontend is now internal only

### Scripts Updated
- **`k8s/build-images.sh`** - Builds nginx image
- **`k8s/deploy.sh`** - Deploys nginx after frontend
- **`k8s/logs.sh`** - Added nginx to available services
- **`k8s/status.sh`** - Updated access information

### Documentation Updated
- **`QUICK_START.md`** - All access URLs updated
- **`KUBERNETES_DEPLOYMENT.md`** - Architecture and access sections updated
- All references to port 30080 now point to nginx instead of frontend

## 🌐 New Access Points

### Docker Compose (Local Development)

| Service | Old URL | New URL |
|---------|---------|---------|
| Application | http://localhost:3000 | **http://localhost** |
| Backend API | http://localhost:8000 | http://localhost/api/ |
| API Docs | http://localhost:8000/docs | **http://localhost/docs** |

### Kubernetes (Minikube)

| Service | Old URL | New URL |
|---------|---------|---------|
| Application | http://MINIKUBE_IP:30080 | **http://MINIKUBE_IP:30080** |
| Backend API | port-forward required | **http://MINIKUBE_IP:30080/api/** |
| API Docs | port-forward required | **http://MINIKUBE_IP:30080/docs** |

## 🔀 Routing Rules

Nginx handles all routing based on URL paths:

### API Routes → Backend

All these paths are proxied to the FastAPI backend:

```
/api/*           → http://backend:8000/
/docs            → http://backend:8000/docs
/openapi.json    → http://backend:8000/openapi.json
/redoc           → http://backend:8000/redoc
```

**Example:**
- Request: `http://localhost/api/items`
- Nginx proxies to: `http://backend:8000/items`

### Frontend Routes → Frontend

All other paths go to Next.js frontend:

```
/*               → http://frontend:3000/
/_next/*         → http://frontend:3000/_next/*  (Next.js assets & HMR)
```

### Health Check

```
/health          → Returns 200 OK (used by Kubernetes probes)
```

## ✨ Benefits

### 1. **Security**
- Backend and frontend not directly exposed to internet
- Single point for security controls (rate limiting, auth, etc.)
- Easy to add SSL/TLS termination

### 2. **Performance**
- Gzip compression enabled
- Connection pooling to backend/frontend
- Can add caching for static assets
- Load balancing across replicas

### 3. **Scalability**
- 2 nginx replicas for high availability
- Can scale independently: `kubectl scale deployment nginx --replicas=5`
- Load balancing built-in

### 4. **Simplified Access**
- One URL for everything
- No need to remember different ports
- API documentation accessible at `/docs`
- Cleaner URLs for end users

### 5. **Flexibility**
- Easy to add new services
- Simple path-based routing
- Can add middleware (auth, logging, etc.)
- Easy to change backend/frontend without changing URLs

### 6. **Monitoring**
- All traffic flows through one point
- Easier to implement logging and metrics
- Single place to add tracing headers

## 🚀 Deployment

### Docker Compose

```bash
# Start everything including nginx
docker compose up --build

# Access the app
open http://localhost
```

### Kubernetes

```bash
# Build images (includes nginx now)
./k8s/build-images.sh

# Deploy (includes nginx)
./k8s/deploy.sh

# Access the app
minikube service -n hello-minikube nginx
```

## 📊 Resource Usage

### Nginx Resources

- **Requests**: 128Mi RAM, 100m CPU
- **Limits**: 256Mi RAM, 200m CPU
- **Replicas**: 2 (for high availability)

This is much lighter than backend/frontend (256-512Mi RAM, 250-500m CPU).

### Total Cluster Resources (with 2 nginx replicas)

- PostgreSQL: 256-512Mi RAM
- Backend: 256-512Mi RAM  
- Frontend: 256-512Mi RAM
- **Nginx × 2: 256-512Mi RAM** (new)

**Total**: ~1-2.5GB RAM minimum recommended for Minikube

## 🔧 Customization

### Adding SSL/TLS

Edit `nginx/nginx.conf` or `k8s/nginx-deployment.yaml` ConfigMap:

```nginx
server {
    listen 443 ssl;
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    # ... rest of config
}
```

### Adding Rate Limiting

```nginx
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;

location /api/ {
    limit_req zone=api burst=20;
    # ... rest of config
}
```

### Adding Basic Auth

```nginx
location /api/ {
    auth_basic "Restricted";
    auth_basic_user_file /etc/nginx/.htpasswd;
    # ... rest of config
}
```

## 🐛 Troubleshooting

### 502 Bad Gateway

Means nginx can't reach backend/frontend:

```bash
# Check if backend is running
kubectl get pods -n hello-minikube -l app=backend

# Check if frontend is running
kubectl get pods -n hello-minikube -l app=frontend

# Check nginx logs
kubectl logs -n hello-minikube -l app=nginx
```

### 504 Gateway Timeout

Means request took too long:

```bash
# Increase timeouts in nginx.conf
proxy_read_timeout 300s;
proxy_connect_timeout 75s;
```

### Can't Access Application

```bash
# Check nginx pods are running
kubectl get pods -n hello-minikube -l app=nginx

# Check nginx service
kubectl get svc -n hello-minikube nginx

# Try port-forward
kubectl port-forward -n hello-minikube svc/nginx 8080:80
# Then visit: http://localhost:8080
```

## 📚 Learn More

- **Nginx Config**: See `nginx/README.md`
- **Deployment Guide**: See `KUBERNETES_DEPLOYMENT.md`
- **Quick Start**: See `QUICK_START.md`

## ✅ Summary

The nginx integration provides:

✅ **Unified entry point** for all traffic  
✅ **Better security** with internal-only backend/frontend  
✅ **High availability** with 2 replicas  
✅ **Load balancing** built-in  
✅ **Easier SSL/TLS** management  
✅ **Better performance** with gzip and connection pooling  
✅ **Simplified access** with clean URLs  
✅ **Production-ready** architecture  

All changes are **backward compatible** with the same external access methods, just routed through nginx now! 🎉

