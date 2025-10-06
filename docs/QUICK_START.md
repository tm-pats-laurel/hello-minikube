# 🚀 Quick Start Guide

## Prerequisites Check

```bash
# Verify installations
docker --version
kubectl version --client
minikube version
```

## 🐳 Option 1: Local Development (Docker Compose)

```bash
# Start everything (with hot reload)
docker compose up --build

# Stop everything
docker compose down

# Stop and remove volumes
docker compose down -v
```

**Access:**
- **Application (via Nginx)**: http://localhost
- **Backend API Docs**: http://localhost/docs
- **Backend API**: http://localhost/api/
- PostgreSQL: localhost:5432 (direct access for debugging)

---

## ☸️ Option 2: Kubernetes (Minikube)

### Quick Start with Makefile (Recommended)

```bash
# One command to set everything up
make dev
```

That's it! Or follow the manual steps below:

### Manual Steps

**Step 1: Start Minikube**

```bash
make minikube-start
# Or: minikube start --cpus=4 --memory=8192
```

**Step 2: Build Images**

```bash
make build-images
# Or: ./k8s/scripts/build-images.sh
```

**Step 3: Deploy to Kubernetes**

```bash
make deploy
# Or: ./k8s/scripts/deploy.sh
```

**Step 4: Get Access Info**

```bash
make access-info
```

**Step 5: Access the Application**

```bash
# Show access URLs
make access-info

# Or use port-forward for localhost access
make port-forward
# Visit: http://localhost:8080
```

**Alternative Methods:**

```bash
# Method 1: Direct NodePort access
minikube ip
# Visit: http://<minikube-ip>:30080

# Method 2: Minikube service command
minikube service -n hello-minikube nginx
```

---

## 🛠️ Common Commands

### Check Status

```bash
make status                    # Quick status overview
make pods                      # List pods
make services                  # List services
make all-resources             # Show everything
```

### View Logs

```bash
make logs-backend              # Backend logs
make logs-frontend             # Frontend logs
make logs-nginx                # Nginx logs
make logs-postgres             # PostgreSQL logs
make logs-all                  # All logs together
```

### Update Code

```bash
# Make your changes...

# Rebuild and restart everything
make rebuild
```

### Restart Services

```bash
make restart-all               # Restart everything
make restart-backend           # Restart backend only
make restart-frontend          # Restart frontend only
make restart-nginx             # Restart nginx only
```

### Scale Services

```bash
make scale-backend REPLICAS=3  # Scale backend to 3 replicas
make scale-frontend REPLICAS=2 # Scale frontend to 2 replicas
make scale-nginx REPLICAS=5    # Scale nginx to 5 replicas
```

### Database Operations

```bash
make db-shell                  # Open PostgreSQL shell
make db-backup FILE=backup.sql # Backup database
make db-restore FILE=backup.sql # Restore database
```

### Debugging

```bash
make shell-backend             # Open shell in backend pod
make shell-frontend            # Open shell in frontend pod
make shell-nginx               # Open shell in nginx pod
make events                    # Show recent events
```

### Cleanup

```bash
make clean                     # Remove application
make minikube-stop             # Stop Minikube
make clean-all                 # Delete everything
```

### Help

```bash
make help                      # Show all available commands
```

---

## 🐛 Troubleshooting

### Check Pod Status

```bash
kubectl get pods -n hello-minikube
kubectl describe pod -n hello-minikube <pod-name>
```

### View Pod Logs

```bash
kubectl logs -n hello-minikube <pod-name> -f
```

### Access Pod Shell

```bash
kubectl exec -n hello-minikube -it <pod-name> -- /bin/sh
```

### Verify Images

```bash
eval $(minikube docker-env)
docker images | grep hello-minikube
```

### Restart Everything

```bash
kubectl rollout restart deployment -n hello-minikube --all
```

---

## 📋 File Structure

```
k8s/
├── namespace.yaml              # Create namespace
├── configmap.yaml              # Non-sensitive config
├── secret.yaml                 # Sensitive data (passwords)
├── postgres-pvc.yaml           # Persistent storage
├── postgres-deployment.yaml    # PostgreSQL
├── backend-deployment.yaml     # FastAPI backend
├── frontend-deployment.yaml    # Next.js frontend
├── nginx-deployment.yaml       # Nginx reverse proxy
└── scripts/
    ├── build-images.sh        # Build Docker images
    ├── deploy.sh              # Deploy everything
    ├── status.sh              # Check status
    ├── logs.sh                # View logs
    └── cleanup.sh             # Remove everything

nginx/
├── nginx.conf                  # Nginx configuration
└── Dockerfile                  # Nginx container image
```

---

## 🎯 Full Deployment Sequence

### Using Makefile (Recommended)

```bash
# Complete setup in one command
make dev

# When done
make clean
make minikube-stop
```

### Manual Commands (Using Scripts Directly)

```bash
# 1. Start Minikube
make minikube-start

# 2. Build images
./k8s/scripts/build-images.sh

# 3. Deploy to Kubernetes
./k8s/scripts/deploy.sh

# 4. Check status
./k8s/scripts/status.sh

# 5. View logs
./k8s/scripts/logs.sh backend

# 6. When done, cleanup
./k8s/scripts/cleanup.sh
make minikube-stop
```

Or use Makefile commands (recommended):

```bash
make dev              # Complete setup
make status           # Check status
make logs-backend     # View logs
make clean            # Cleanup
```

---

## 🌟 What You Get

✅ **Backend**: FastAPI with async/await, PostgreSQL, Pydantic  
✅ **Frontend**: Next.js 15, React 19, shadcn/ui, TypeScript  
✅ **Database**: PostgreSQL 15 with persistent storage  
✅ **Reverse Proxy**: Nginx for routing and load balancing  
✅ **Infrastructure**: Complete Kubernetes manifests  
✅ **Developer Tools**: Hot reload, scripts, logging  
✅ **Production Ready**: Health checks, resource limits, probes  

---

## 📚 Learn More

- **Makefile Commands**: Run `make help` to see all available commands
- **Local Development Guide**: See `LOCAL_DEVELOPMENT.md` for detailed workflow
- **Kubernetes Guide**: See `KUBERNETES_DEPLOYMENT.md` for architecture details
- **Nginx Integration**: See `NGINX_INTEGRATION.md` for proxy configuration
- **K8s Documentation**: See `k8s/README.md`

**Quick Links:**
- API Docs (Compose): http://localhost/docs
- API Docs (K8s): http://<minikube-ip>:30080/docs

---

**Need Help?**
- Run `make help` to see all commands
- Check `LOCAL_DEVELOPMENT.md` for troubleshooting
- View logs with `make logs-<service>`

