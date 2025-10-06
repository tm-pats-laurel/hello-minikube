# Kubernetes Deployment Guide

This directory contains Kubernetes manifests for deploying the full stack application (PostgreSQL + FastAPI + Next.js) to Minikube.

## Prerequisites

1. **Minikube** installed and running
2. **kubectl** configured to use Minikube context
3. **Docker images** built and loaded into Minikube

## Quick Start

### 1. Start Minikube

```bash
minikube start
```

### 2. Build and Load Docker Images

Point your shell to Minikube's Docker daemon:

```bash
# For Linux/macOS (bash/zsh)
eval $(minikube docker-env)

# For Windows PowerShell
& minikube -p minikube docker-env --shell powershell | Invoke-Expression
```

Build the images:

```bash
# From the project root directory
cd /home/pats/practice/hello-minikube

# Build backend image
docker build -t hello-minikube-backend:latest ./backend

# Build frontend image
docker build -t hello-minikube-frontend:latest ./frontend
```

### 3. Deploy to Kubernetes

Apply the manifests in order:

```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Create config and secrets
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml

# Create persistent volume for PostgreSQL
kubectl apply -f k8s/postgres-pvc.yaml

# Deploy PostgreSQL
kubectl apply -f k8s/postgres-deployment.yaml

# Wait for PostgreSQL to be ready
kubectl wait --for=condition=ready pod -l app=postgres -n hello-minikube --timeout=120s

# Deploy backend
kubectl apply -f k8s/backend-deployment.yaml

# Wait for backend to be ready
kubectl wait --for=condition=ready pod -l app=backend -n hello-minikube --timeout=120s

# Deploy frontend
kubectl apply -f k8s/frontend-deployment.yaml
```

Or apply all at once:

```bash
kubectl apply -f k8s/
```

### 4. Access the Application

Get the Minikube IP:

```bash
minikube ip
```

Access the application:

- **Frontend**: `http://<minikube-ip>:30080`
- **Backend API**: Use port-forward to access directly

```bash
# Forward backend to localhost:8000
kubectl port-forward -n hello-minikube svc/backend 8000:8000

# Forward frontend to localhost:3000 (alternative to NodePort)
kubectl port-forward -n hello-minikube svc/frontend 3000:3000
```

Or use Minikube service command:

```bash
# Open frontend in browser
minikube service -n hello-minikube frontend --url
```

## Verify Deployment

### Check all resources

```bash
kubectl get all -n hello-minikube
```

### Check pods status

```bash
kubectl get pods -n hello-minikube
```

### Check services

```bash
kubectl get svc -n hello-minikube
```

### View logs

```bash
# PostgreSQL logs
kubectl logs -n hello-minikube -l app=postgres -f

# Backend logs
kubectl logs -n hello-minikube -l app=backend -f

# Frontend logs
kubectl logs -n hello-minikube -l app=frontend -f
```

### Describe resources (for debugging)

```bash
# Describe a pod
kubectl describe pod -n hello-minikube -l app=backend

# Describe a service
kubectl describe svc -n hello-minikube backend
```

## Configuration

### ConfigMap (k8s/configmap.yaml)

Contains non-sensitive configuration:
- `DB_HOST`: postgres
- `DB_NAME`: appdb
- `DB_USER`: appuser

### Secret (k8s/secret.yaml)

Contains sensitive data:
- `DB_PASSWORD`: supersecret

**⚠️ Important**: In production, use proper secret management (e.g., Sealed Secrets, Vault, or cloud provider secret managers).

## Scaling

Scale deployments:

```bash
# Scale backend
kubectl scale deployment backend -n hello-minikube --replicas=3

# Scale frontend
kubectl scale deployment frontend -n hello-minikube --replicas=2
```

**Note**: PostgreSQL is set to 1 replica (stateful service). For high availability, consider using a StatefulSet or managed database service.

## Updating Images

After making code changes and rebuilding images:

```bash
# Delete and recreate the deployment to pull new images
kubectl rollout restart deployment/backend -n hello-minikube
kubectl rollout restart deployment/frontend -n hello-minikube
```

Or delete and reapply:

```bash
kubectl delete -f k8s/backend-deployment.yaml
kubectl delete -f k8s/frontend-deployment.yaml

# Rebuild images with Minikube's Docker
docker build -t hello-minikube-backend:latest ./backend
docker build -t hello-minikube-frontend:latest ./frontend

# Reapply
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml
```

## Cleanup

Remove all resources:

```bash
# Delete all resources in the namespace
kubectl delete namespace hello-minikube
```

Or delete individually:

```bash
kubectl delete -f k8s/frontend-deployment.yaml
kubectl delete -f k8s/backend-deployment.yaml
kubectl delete -f k8s/postgres-deployment.yaml
kubectl delete -f k8s/postgres-pvc.yaml
kubectl delete -f k8s/secret.yaml
kubectl delete -f k8s/configmap.yaml
kubectl delete -f k8s/namespace.yaml
```

Stop Minikube:

```bash
minikube stop

# Optional: Delete the Minikube cluster
minikube delete
```

## Troubleshooting

### Pods not starting

```bash
# Check pod events
kubectl describe pod -n hello-minikube <pod-name>

# Check logs
kubectl logs -n hello-minikube <pod-name>
```

### Image pull errors

Ensure you're using Minikube's Docker daemon:

```bash
eval $(minikube docker-env)
docker images | grep hello-minikube
```

### Database connection issues

```bash
# Check if PostgreSQL is ready
kubectl get pods -n hello-minikube -l app=postgres

# Test database connectivity from backend pod
kubectl exec -n hello-minikube -it <backend-pod-name> -- sh
# Inside the pod:
# ping postgres
# (if psql is available) psql -h postgres -U appuser -d appdb
```

### Frontend can't reach backend

```bash
# Check if backend service exists
kubectl get svc -n hello-minikube backend

# Check backend logs for errors
kubectl logs -n hello-minikube -l app=backend
```

## Resource Management

The manifests include resource requests and limits:

- **PostgreSQL**: 256Mi-512Mi RAM, 250m-500m CPU
- **Backend**: 256Mi-512Mi RAM, 250m-500m CPU
- **Frontend**: 256Mi-512Mi RAM, 250m-500m CPU

Adjust these based on your needs in the respective deployment files.

## Health Checks

All services include:
- **Liveness probes**: Restart container if unhealthy
- **Readiness probes**: Remove from service if not ready

This ensures reliable deployments and traffic routing.

## Production Considerations

For production deployments, consider:

1. **Secrets Management**: Use external secret managers
2. **Ingress**: Replace NodePort with Ingress for better routing
3. **TLS**: Enable HTTPS with cert-manager
4. **Monitoring**: Add Prometheus and Grafana
5. **Logging**: Implement centralized logging (ELK, Loki)
6. **Backup**: Implement database backup strategies
7. **StatefulSet**: Use StatefulSet for PostgreSQL
8. **Horizontal Pod Autoscaler**: Enable HPA for auto-scaling
9. **Resource Quotas**: Set namespace resource quotas
10. **Network Policies**: Implement network security policies

