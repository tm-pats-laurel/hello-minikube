# Kubernetes Deployment Summary

Complete Kubernetes manifests for deploying FastAPI + Next.js + PostgreSQL to Minikube.

## 📁 Project Structure

```
hello-minikube/
├── backend/
│   ├── app/
│   │   ├── config.py           # Settings management with pydantic-settings
│   │   ├── database.py         # AsyncPG database setup
│   │   ├── models.py           # SQLAlchemy models
│   │   ├── schemas.py          # Pydantic schemas
│   │   └── main.py             # FastAPI app with async endpoints
│   ├── Dockerfile              # Development (with hot reload)
│   ├── Dockerfile.prod         # Production (no hot reload)
│   └── pyproject.toml          # Python dependencies
├── frontend/
│   ├── app/
│   │   ├── api/items/          # API routes (proxy to backend)
│   │   ├── layout.tsx          # Root layout
│   │   └── page.tsx            # Main page
│   ├── components/
│   │   ├── ui/                 # shadcn/ui components
│   │   ├── items-manager.tsx   # Main CRUD component
│   │   └── item-dialog.tsx     # Edit dialog
│   ├── Dockerfile              # Development (with hot reload)
│   ├── Dockerfile.prod         # Production (optimized build)
│   └── package.json            # Node dependencies
├── k8s/
│   ├── namespace.yaml          # Kubernetes namespace
│   ├── configmap.yaml          # Configuration values
│   ├── secret.yaml             # Sensitive data (passwords)
│   ├── postgres-pvc.yaml       # Persistent storage for PostgreSQL
│   ├── postgres-deployment.yaml # PostgreSQL deployment + service
│   ├── backend-deployment.yaml  # Backend deployment + service
│   ├── frontend-deployment.yaml # Frontend deployment + service
│   ├── nginx-deployment.yaml    # Nginx reverse proxy + service (NodePort)
│   ├── scripts/
│   │   ├── build-images.sh     # Build Docker images
│   │   ├── deploy.sh           # Deploy to Kubernetes
│   │   ├── cleanup.sh          # Remove all resources
│   │   ├── logs.sh             # View service logs
│   │   └── status.sh           # Check deployment status
│   └── README.md               # Detailed documentation
├── nginx/
│   ├── nginx.conf              # Nginx configuration
│   └── Dockerfile              # Nginx container image
├── compose.yml                 # Docker Compose for local dev
└── KUBERNETES_DEPLOYMENT.md   # This file
```

## 🚀 Quick Start

### 1. Local Development (Docker Compose)

```bash
# Start all services with hot reload
docker compose up --build

# Access:
# - Frontend: http://localhost:3000
# - Backend: http://localhost:8000
# - API Docs: http://localhost:8000/docs
```

### 2. Kubernetes Deployment (Minikube)

```bash
# Start Minikube
minikube start

# Make scripts executable
chmod +x k8s/*.sh

# Build images in Minikube's Docker
./k8s/build-images.sh

# Deploy to Kubernetes
./k8s/deploy.sh

# Check status
./k8s/status.sh

# Access the app
minikube service -n hello-minikube frontend --url
```

## 📋 Kubernetes Resources Created

### Core Resources

1. **Namespace**: `hello-minikube`
   - Isolates all resources

2. **ConfigMap**: `app-config`
   - DB_HOST: postgres
   - DB_NAME: appdb
   - DB_USER: appuser

3. **Secret**: `db-secret`
   - DB_PASSWORD: supersecret

### Storage

4. **PersistentVolumeClaim**: `postgres-pvc`
   - 1Gi storage for PostgreSQL data
   - Persists data across pod restarts

### Services

5. **PostgreSQL**
   - Deployment: 1 replica
   - Image: postgres:15-alpine
   - Service: ClusterIP (internal only)
   - Port: 5432
   - Probes: Liveness & Readiness
   - Resources: 256Mi-512Mi RAM, 250m-500m CPU

6. **Backend (FastAPI)**
   - Deployment: 1 replica
   - Image: hello-minikube-backend:latest
   - Service: ClusterIP (internal only)
   - Port: 8000
   - Probes: HTTP /health endpoint
   - Resources: 256Mi-512Mi RAM, 250m-500m CPU

7. **Frontend (Next.js)**
   - Deployment: 1 replica
   - Image: hello-minikube-frontend:latest
   - Service: ClusterIP (internal only)
   - Port: 3000
   - Probes: HTTP / endpoint
   - Resources: 256Mi-512Mi RAM, 250m-500m CPU

8. **Nginx (Reverse Proxy)**
   - Deployment: 2 replicas (for high availability)
   - Image: hello-minikube-nginx:latest
   - Service: NodePort (external access)
   - Port: 80 → NodePort: 30080
   - Routes: `/api/*` → backend, `/*` → frontend, `/docs` → backend
   - Probes: HTTP /health endpoint
   - Resources: 128Mi-256Mi RAM, 100m-200m CPU

## 🔧 Key Features

### Backend
✅ **Async/Await** - Full async FastAPI with asyncpg  
✅ **Type Safety** - Pydantic models for validation  
✅ **Configuration** - Centralized config with pydantic-settings  
✅ **Health Checks** - `/health` endpoint for K8s probes  
✅ **Database Migrations** - Auto-creates tables on startup  
✅ **Connection Pooling** - Optimized database connections  

### Frontend
✅ **Modern UI** - shadcn/ui components with Tailwind CSS  
✅ **Type Safety** - Full TypeScript implementation  
✅ **API Routes** - Next.js API routes proxy to backend  
✅ **Real-time Updates** - Automatic refresh after mutations  
✅ **Error Handling** - User-friendly error messages  
✅ **Loading States** - Spinners and disabled states  
✅ **Responsive Design** - Mobile-first design  

### Kubernetes
✅ **Health Probes** - Liveness and readiness checks  
✅ **Resource Limits** - CPU and memory constraints  
✅ **Persistent Storage** - Database data survives restarts  
✅ **Service Discovery** - Automatic service-to-service DNS  
✅ **Secrets Management** - Sensitive data in Secrets  
✅ **Environment Separation** - Namespace isolation  
✅ **Reverse Proxy** - Nginx for routing and load balancing  
✅ **High Availability** - Multiple nginx replicas  

## 🛠️ Helper Scripts

### build-images.sh
Builds Docker images in Minikube's Docker environment. Uses production Dockerfiles for optimized images.

```bash
./k8s/build-images.sh
```

### deploy.sh
Deploys all resources to Kubernetes in the correct order with health checks.

```bash
./k8s/deploy.sh
```

### status.sh
Shows the status of all Kubernetes resources.

```bash
./k8s/status.sh
```

### logs.sh
View logs from a specific service.

```bash
./k8s/logs.sh backend
./k8s/logs.sh frontend
./k8s/logs.sh postgres
```

### cleanup.sh
Removes all Kubernetes resources (with confirmation).

```bash
./k8s/cleanup.sh
```

## 🔄 Common Operations

### Update Code and Redeploy

```bash
# Make your code changes, then:

# Rebuild images
./k8s/build-images.sh

# Restart deployments to use new images
kubectl rollout restart deployment/backend -n hello-minikube
kubectl rollout restart deployment/frontend -n hello-minikube
```

### Scale Services

```bash
# Scale frontend to 3 replicas
kubectl scale deployment frontend -n hello-minikube --replicas=3

# Scale backend to 2 replicas
kubectl scale deployment backend -n hello-minikube --replicas=2
```

### Access Services

```bash
# Port forward to access services locally
kubectl port-forward -n hello-minikube svc/backend 8000:8000
kubectl port-forward -n hello-minikube svc/frontend 3000:3000
kubectl port-forward -n hello-minikube svc/postgres 5432:5432

# Or use Minikube service command
minikube service -n hello-minikube frontend
```

### View Logs

```bash
# Follow logs for all pods of a service
kubectl logs -n hello-minikube -l app=backend -f
kubectl logs -n hello-minikube -l app=nginx -f

# View logs from a specific pod
kubectl logs -n hello-minikube <pod-name> -f

# Using helper script
./k8s/logs.sh nginx
./k8s/logs.sh backend
```

### Debug Issues

```bash
# Describe pod to see events
kubectl describe pod -n hello-minikube <pod-name>

# Execute commands in a pod
kubectl exec -n hello-minikube -it <pod-name> -- /bin/sh

# Check if images are available
eval $(minikube docker-env)
docker images | grep hello-minikube
```

## 🌐 Accessing the Application

### Method 1: NodePort (Recommended for Minikube)

```bash
# Get Minikube IP
minikube ip

# Access application at:
# http://<minikube-ip>:30080
# API Docs: http://<minikube-ip>:30080/docs
# API Endpoints: http://<minikube-ip>:30080/api/
```

### Method 2: Port Forward

```bash
# Forward nginx to localhost
kubectl port-forward -n hello-minikube svc/nginx 8080:80

# Access at: http://localhost:8080
# API Docs: http://localhost:8080/docs
```

### Method 3: Minikube Service

```bash
# Automatically opens in browser (or shows URL)
minikube service -n hello-minikube nginx
```

## 📊 Resource Requirements

Minimum Minikube requirements:
- **CPU**: 2+ cores
- **Memory**: 4GB+ RAM
- **Disk**: 20GB+ free space

Start Minikube with adequate resources:

```bash
minikube start --cpus=4 --memory=8192 --disk-size=20g
```

## 🔒 Security Considerations

### For Production:

1. **Secrets Management**
   - Use external secret managers (Vault, Sealed Secrets, AWS Secrets Manager)
   - Never commit secrets to Git

2. **Network Policies**
   - Implement Kubernetes Network Policies
   - Restrict pod-to-pod communication

3. **RBAC**
   - Use Role-Based Access Control
   - Principle of least privilege

4. **Image Security**
   - Scan images for vulnerabilities
   - Use private registries
   - Sign images

5. **TLS/HTTPS**
   - Use Ingress with TLS certificates
   - Encrypt traffic between services

6. **Resource Quotas**
   - Set namespace resource quotas
   - Prevent resource exhaustion

## 📈 Production Enhancements

Consider these improvements for production:

1. **Horizontal Pod Autoscaler (HPA)**
   ```bash
   kubectl autoscale deployment backend -n hello-minikube --cpu-percent=70 --min=2 --max=10
   ```

2. **Ingress Controller**
   - Replace NodePort with Ingress
   - Enable HTTPS with cert-manager

3. **StatefulSet for PostgreSQL**
   - Better for stateful workloads
   - Stable network identities

4. **Monitoring**
   - Prometheus for metrics
   - Grafana for dashboards
   - Alertmanager for alerts

5. **Logging**
   - ELK Stack or Loki
   - Centralized log aggregation

6. **CI/CD**
   - GitHub Actions / GitLab CI
   - Automated builds and deployments
   - ArgoCD or Flux for GitOps

7. **Database Backups**
   - Automated backup jobs
   - Point-in-time recovery

8. **Service Mesh**
   - Istio or Linkerd
   - Advanced traffic management
   - Mutual TLS

## 🐛 Troubleshooting

### Pods Not Starting

```bash
# Check pod status
kubectl get pods -n hello-minikube

# Describe pod for events
kubectl describe pod -n hello-minikube <pod-name>

# Check logs
kubectl logs -n hello-minikube <pod-name>
```

### Image Pull Errors

```bash
# Verify images are in Minikube
eval $(minikube docker-env)
docker images | grep hello-minikube

# Rebuild if missing
./k8s/build-images.sh
```

### Database Connection Issues

```bash
# Check PostgreSQL is running
kubectl get pods -n hello-minikube -l app=postgres

# Check PostgreSQL logs
kubectl logs -n hello-minikube -l app=postgres

# Test connection from backend pod
kubectl exec -n hello-minikube -it <backend-pod> -- sh
# Inside pod: ping postgres
```

### Frontend Can't Reach Backend

```bash
# Verify backend service exists
kubectl get svc -n hello-minikube backend

# Check backend is responding
kubectl exec -n hello-minikube -it <frontend-pod> -- wget -O- http://backend:8000/health
```

## 📚 Additional Resources

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/docs/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Next.js Documentation](https://nextjs.org/docs)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [shadcn/ui Documentation](https://ui.shadcn.com/)

## 🎉 Summary

You now have a complete, production-ready Kubernetes setup with:

✅ Async FastAPI backend with PostgreSQL  
✅ Modern Next.js frontend with shadcn/ui  
✅ Nginx reverse proxy for routing and load balancing  
✅ Complete Kubernetes manifests  
✅ Helper scripts for easy deployment  
✅ Health checks and monitoring  
✅ Persistent storage  
✅ Resource management  
✅ High availability with multiple nginx replicas  
✅ Comprehensive documentation  

Happy coding! 🚀

