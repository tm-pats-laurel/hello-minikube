# Documentation Index

Welcome to the hello-minikube documentation! This directory contains all the guides you need to get started and work with the project.

## 📚 Documentation

### Quick Start
**[QUICK_START.md](QUICK_START.md)** - Get up and running quickly with Docker Compose or Kubernetes.

Start here if you're new to the project!

### Local Development
**[LOCAL_DEVELOPMENT.md](LOCAL_DEVELOPMENT.md)** - Complete guide for developing locally with Minikube.

Learn how to replicate the Docker Compose experience with Kubernetes, daily workflows, troubleshooting, and pro tips.

### Kubernetes Deployment
**[KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)** - Comprehensive Kubernetes deployment guide.

Detailed information about architecture, resources, configuration, and production deployment.

### Nginx Integration
**[NGINX_INTEGRATION.md](NGINX_INTEGRATION.md)** - Nginx reverse proxy setup and configuration.

Learn about the Nginx integration, routing rules, benefits, and customization options.

## 🗂️ Additional Documentation

- **[../k8s/README.md](../k8s/README.md)** - Kubernetes manifests and deployment details
- **[../nginx/README.md](../nginx/README.md)** - Nginx configuration guide
- **[../backend/README.md](../backend/README.md)** - Backend API documentation
- **[../frontend/README.md](../frontend/README.md)** - Frontend application documentation

## 🎯 Where to Start?

### I want to...

**...quickly try the application**
→ [QUICK_START.md](QUICK_START.md)

**...develop locally with Kubernetes**
→ [LOCAL_DEVELOPMENT.md](LOCAL_DEVELOPMENT.md)

**...understand the architecture**
→ [KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)

**...configure the nginx proxy**
→ [NGINX_INTEGRATION.md](NGINX_INTEGRATION.md)

**...use the Makefile commands**
→ See [QUICK_START.md#common-commands](QUICK_START.md#🛠️-common-commands) or run `make help`

## 🔧 Quick Commands

```bash
# See all available make commands
make help

# Quick setup
make dev

# Check status
make status

# View logs
make logs-backend
make logs-frontend
make logs-nginx

# Cleanup
make clean
```

## 📖 Documentation Structure

```
docs/
├── README.md                    # This file - documentation index
├── QUICK_START.md              # Quick start guide
├── LOCAL_DEVELOPMENT.md        # Local development with Minikube
├── KUBERNETES_DEPLOYMENT.md    # Complete K8s deployment guide
└── NGINX_INTEGRATION.md        # Nginx proxy integration

k8s/
└── README.md                    # Kubernetes manifests details

nginx/
└── README.md                    # Nginx configuration guide

backend/
└── README.md                    # Backend API documentation

frontend/
└── README.md                    # Frontend app documentation
```

## 🤝 Contributing

When adding new documentation:
1. Place general guides in `docs/`
2. Place component-specific docs in their respective directories
3. Update this README.md index
4. Use clear, descriptive titles
5. Include code examples
6. Add emoji for visual clarity 🎉

## 📝 Documentation Guidelines

- Use Markdown format
- Include code examples for all commands
- Add troubleshooting sections
- Keep guides focused and concise
- Link between related docs
- Update docs when features change

## 🆘 Need Help?

1. Check [QUICK_START.md](QUICK_START.md) for common issues
2. Review [LOCAL_DEVELOPMENT.md](LOCAL_DEVELOPMENT.md) troubleshooting section
3. Run `make help` to see all available commands
4. Check logs with `make logs-<service>`
5. View pod status with `make status`

Happy coding! 🚀

