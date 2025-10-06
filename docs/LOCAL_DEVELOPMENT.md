# Local Development with Minikube

This guide explains how to replicate the Docker Compose development experience using Minikube and Kubernetes.

## 🎯 Goal

Run the entire application stack locally with Kubernetes, just like you would with `docker compose up`, but with all the benefits of Kubernetes (service discovery, load balancing, health checks, etc.).

## 📋 Prerequisites

Make sure you have these installed:

```bash
# Check installations
docker --version        # Docker Desktop or Docker Engine
kubectl version --client # Kubernetes CLI
minikube version       # Minikube
make --version         # GNU Make (usually pre-installed on macOS/Linux)
```

If Make is not installed:
- **macOS**: `brew install make` or use built-in make
- **Linux**: Usually pre-installed, or `sudo apt install make`
- **Windows**: Use WSL2 or install via Chocolatey

## 🚀 Quick Start (TL;DR)

```bash
# One command to set everything up
make dev

# When done
make clean
```

That's it! Your application is now running on Kubernetes locally.

---

## 📖 Step-by-Step Guide

### 1. Initial Setup

```bash
# Start Minikube with adequate resources
make minikube-start
```

This starts Minikube with:
- 4 CPU cores
- 8GB RAM
- 20GB disk space

**First time?** This may take 2-5 minutes to download and set up.

### 2. Build Images

```bash
# Build all Docker images in Minikube's Docker environment
make build-images
```

This builds:
- Backend image (FastAPI + Python)
- Frontend image (Next.js + React)
- Nginx image (reverse proxy)

**Time**: ~2-5 minutes depending on your machine.

### 3. Deploy to Kubernetes

```bash
# Deploy everything to Kubernetes
make deploy
```

This creates:
- Namespace (`hello-minikube`)
- ConfigMap and Secret (configuration)
- PostgreSQL with persistent storage
- Backend service
- Frontend service
- Nginx reverse proxy

**Time**: ~1-2 minutes.

### 4. Access Your Application

```bash
# Show access information
make access-info
```

You'll see:
```
Application:  http://192.168.49.2:30080
API Docs:     http://192.168.49.2:30080/docs
API:          http://192.168.49.2:30080/api/
```

**Visit the application**: Open the URL in your browser!

---

## 🔄 Docker Compose vs Kubernetes Comparison

### Docker Compose Workflow

```bash
# Start
docker compose up --build

# Stop
docker compose down

# View logs
docker compose logs -f backend

# Access
http://localhost (nginx)
http://localhost:8000 (backend - direct)
http://localhost:3000 (frontend - direct)
```

### Kubernetes (Minikube) Workflow

```bash
# Start (one-time setup)
make dev

# Stop
make minikube-stop

# View logs
make logs-backend

# Access
http://MINIKUBE_IP:30080 (via nginx)
make port-forward  # Then http://localhost:8080
```

### Key Differences

| Aspect | Docker Compose | Kubernetes (Minikube) |
|--------|---------------|----------------------|
| **Startup** | `docker compose up` | `make dev` (first time), then `make deploy` |
| **Access** | localhost directly | Minikube IP or port-forward |
| **Logs** | `docker compose logs` | `make logs-backend` |
| **Restart** | `docker compose restart` | `make restart-all` |
| **Scale** | Edit compose.yml | `make scale-backend REPLICAS=3` |
| **Hot Reload** | Yes (with volumes) | Not in production images |
| **Cleanup** | `docker compose down` | `make clean` |

---

## 🛠️ Common Development Tasks

### Viewing Logs

```bash
# Backend logs
make logs-backend

# Frontend logs
make logs-frontend

# Nginx logs
make logs-nginx

# All logs together
make logs-all
```

### Checking Status

```bash
# Quick status overview
make status

# List pods
make pods

# List services
make services

# Everything
make all-resources
```

### Restarting Services

```bash
# Restart everything
make restart-all

# Restart specific service
make restart-backend
make restart-frontend
make restart-nginx
```

### Scaling Services

```bash
# Scale backend to 3 replicas
make scale-backend REPLICAS=3

# Scale frontend to 2 replicas
make scale-frontend REPLICAS=2

# Scale nginx to 5 replicas
make scale-nginx REPLICAS=5
```

### Rebuilding After Code Changes

```bash
# Rebuild images and restart deployments
make rebuild
```

This is equivalent to `docker compose up --build` but for Kubernetes.

### Port Forwarding (Alternative Access)

If you prefer `localhost` like Docker Compose:

```bash
# Forward nginx to localhost:8080
make port-forward

# In another terminal, forward backend
make port-forward-backend

# Forward frontend
make port-forward-frontend
```

Then access:
- Application: http://localhost:8080
- API Docs: http://localhost:8080/docs
- Backend (direct): http://localhost:8000
- Frontend (direct): http://localhost:3000

---

## 🐛 Debugging

### View Pod Logs

```bash
# Tail logs (like docker compose logs -f)
make logs-backend

# Or manually
kubectl logs -n hello-minikube -l app=backend -f
```

### Open Shell in Container

```bash
# Backend shell
make shell-backend

# Frontend shell
make shell-frontend

# Nginx shell
make shell-nginx
```

### Check Pod Status

```bash
# Watch pods in real-time
make watch-pods

# Describe a specific pod
make describe-pod POD=backend-xxxxx-yyyyy

# View events
make events
```

### Database Access

```bash
# Open PostgreSQL shell
make db-shell

# Backup database
make db-backup FILE=my-backup.sql

# Restore database
make db-restore FILE=my-backup.sql

# Port forward to access with external tools
make port-forward-postgres
# Then: psql -h localhost -U appuser -d appdb
```

---

## 🔄 Daily Development Workflow

### Morning - Start Work

```bash
# Option 1: If Minikube is stopped
make minikube-start
make deploy
make access-info

# Option 2: If everything is already running
make status
make access-info
```

### During Development

```bash
# Make code changes...

# Rebuild and restart
make rebuild

# Check logs
make logs-backend

# Test
make test-all
```

### Evening - End of Day

```bash
# Option 1: Keep Minikube running (faster next day)
# Just close your terminal - everything keeps running

# Option 2: Stop to save resources
make minikube-stop

# Option 3: Clean up completely
make clean
make minikube-stop
```

---

## 💡 Pro Tips

### 1. Use Make Aliases

Add to your shell config (`~/.bashrc`, `~/.zshrc`):

```bash
alias k="kubectl"
alias kn="kubectl -n hello-minikube"
alias mkube="make"
```

Then use:
```bash
mkube dev          # Instead of: make dev
kn get pods        # Instead of: kubectl get pods -n hello-minikube
```

### 2. Watch Resources

Open multiple terminal windows:

**Terminal 1** - Watch pods:
```bash
make watch-pods
```

**Terminal 2** - Watch logs:
```bash
make logs-backend
```

**Terminal 3** - Development terminal:
```bash
# Your normal work
```

### 3. Faster Rebuilds

If you only changed backend code:
```bash
# Only rebuild backend
eval $(minikube docker-env)
docker build -f backend/Dockerfile.prod -t hello-minikube-backend:latest backend
make restart-backend
```

### 4. Access Kubernetes Dashboard

For a GUI view:
```bash
make minikube-dashboard
```

This opens the Kubernetes dashboard in your browser - great for visualizing your cluster!

### 5. Quick Health Checks

```bash
# Test all services
make test-all

# Or manually test
curl http://$(minikube ip):30080/health
curl http://$(minikube ip):30080/api/items
```

---

## 🆚 When to Use What?

### Use Docker Compose When:

✅ Quick prototyping  
✅ Simple applications  
✅ Hot reload is critical  
✅ Don't need Kubernetes features  
✅ Working on frontend/backend separately  

### Use Kubernetes (Minikube) When:

✅ Testing production-like environment  
✅ Learning Kubernetes  
✅ Need service mesh features  
✅ Testing load balancing  
✅ Testing health probes and restarts  
✅ Preparing for cloud deployment  
✅ Need multiple replicas locally  

### Use Both!

Best approach: **Develop with Docker Compose, test with Kubernetes**

```bash
# Day-to-day development
docker compose up --build

# Before committing/deploying
make dev
# Test your changes in Kubernetes
make clean
```

---

## 🎓 Learning Resources

### Makefile Commands

```bash
# See all available commands
make help
```

This shows organized commands with descriptions.

### Kubernetes Concepts

As you use Minikube, you'll learn:

- **Pods**: Containers running in Kubernetes
- **Deployments**: How to manage pods
- **Services**: How pods communicate
- **ConfigMaps/Secrets**: Configuration management
- **PVCs**: Persistent storage
- **Health Probes**: Automatic health checks

---

## 📊 Resource Usage

### Minikube Defaults

```
CPU:     4 cores
Memory:  8GB
Disk:    20GB
```

### Application Usage

```
PostgreSQL: 256-512Mi RAM, 250-500m CPU
Backend:    256-512Mi RAM, 250-500m CPU
Frontend:   256-512Mi RAM, 250-500m CPU
Nginx (×2): 256-512Mi RAM, 100-200m CPU

Total: ~1-2.5GB RAM minimum
```

### Adjusting Resources

Edit the Makefile:

```makefile
MINIKUBE_CPUS := 2        # Change to 2 cores
MINIKUBE_MEMORY := 4096   # Change to 4GB
```

Then restart:
```bash
make minikube-delete
make minikube-start
```

---

## 🚨 Troubleshooting

### Minikube Won't Start

```bash
# Check status
make minikube-status

# Try deleting and recreating
make minikube-delete
make minikube-start
```

### Pods Not Starting

```bash
# Check pod status
make pods

# Describe the problematic pod
make describe-pod POD=backend-xxxxx

# Check events
make events

# Check logs
make logs-backend
```

### Images Not Found

```bash
# Ensure you're using Minikube's Docker
eval $(minikube docker-env)

# Rebuild images
make build-images

# Verify images exist
make list-images
```

### Can't Access Application

```bash
# Get Minikube IP
make minikube-ip

# Check nginx service
make services

# Try port-forward instead
make port-forward
# Then: http://localhost:8080
```

### Out of Resources

```bash
# Check resource usage
make top-pods
make top-nodes

# Scale down
make scale-backend REPLICAS=1
make scale-frontend REPLICAS=1
make scale-nginx REPLICAS=1
```

---

## 🧹 Cleanup

### Remove Application Only

```bash
make clean
```

Keeps Minikube running but removes all application resources.

### Stop Minikube (Keep Cluster)

```bash
make minikube-stop
```

Minikube cluster still exists, just paused. Fast to restart.

### Delete Everything

```bash
make clean-all
```

Removes application and deletes Minikube cluster completely.

---

## 📚 Comparison Cheat Sheet

| Task | Docker Compose | Minikube + Make |
|------|---------------|-----------------|
| **Start** | `docker compose up` | `make dev` |
| **Stop** | `Ctrl+C` or `docker compose down` | `make minikube-stop` |
| **Logs** | `docker compose logs -f SERVICE` | `make logs-SERVICE` |
| **Restart** | `docker compose restart SERVICE` | `make restart-SERVICE` |
| **Rebuild** | `docker compose up --build` | `make rebuild` |
| **Scale** | Edit compose.yml | `make scale-SERVICE REPLICAS=N` |
| **Shell** | `docker compose exec SERVICE sh` | `make shell-SERVICE` |
| **Status** | `docker compose ps` | `make status` |
| **Clean** | `docker compose down -v` | `make clean` |
| **Access** | `http://localhost` | `http://$(minikube ip):30080` or `make port-forward` |

---

## 🎉 Summary

You now know how to:

✅ Start Minikube for local development  
✅ Build and deploy your application  
✅ Access services like with Docker Compose  
✅ View logs and debug issues  
✅ Restart and scale services  
✅ Clean up when done  

**Quick Reference:**

```bash
# Complete setup
make dev

# Daily work
make rebuild        # After code changes
make logs-backend   # View logs
make status         # Check status

# Access
make access-info    # Get URLs
make port-forward   # Use localhost

# Cleanup
make clean          # Remove app
make minikube-stop  # Stop cluster
```

Happy developing with Kubernetes! 🚀

