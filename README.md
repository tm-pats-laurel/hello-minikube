# Hello Minikube

Full-stack application with FastAPI backend, Next.js frontend, PostgreSQL database, and Nginx reverse proxy - ready for deployment to Kubernetes (Minikube) or local development with Docker Compose.

## 🚀 Quick Start

```bash
# Option 1: Docker Compose (fastest)
docker compose up --build
# Visit: http://localhost

# Option 2: Kubernetes (Minikube)
make dev
# Visit: http://$(minikube ip):30080
```

## 📚 Documentation

All documentation is in the [`docs/`](docs/) directory:

- **[Quick Start Guide](docs/QUICK_START.md)** - Get started in minutes
- **[Local Development](docs/LOCAL_DEVELOPMENT.md)** - Develop with Minikube
- **[Kubernetes Deployment](docs/KUBERNETES_DEPLOYMENT.md)** - Complete K8s guide
- **[Nginx Integration](docs/NGINX_INTEGRATION.md)** - Reverse proxy setup

## 🏗️ Architecture

```
┌─────────────────────────────────┐
│    External Traffic (Port 80)   │
└────────────┬────────────────────┘
             │
    ┌────────▼────────┐
    │  Nginx (×2)     │  ← Reverse Proxy & Load Balancer
    │  Port 80        │
    └─┬───────────┬───┘
      │           │
      │ /api/*    │ /*
      │ /docs     │
      │           │
  ┌───▼───┐   ┌──▼─────┐
  │Backend│   │Frontend│
  │ :8000 │   │ :3000  │
  │       │   │        │
  └───┬───┘   └────────┘
      │
  ┌───▼────┐
  │Postgres│
  │ :5432  │
  └────────┘
```

## 🛠️ Tech Stack

### Backend
- **FastAPI** - Modern Python web framework
- **PostgreSQL** - Relational database
- **SQLAlchemy** - ORM with async support
- **Pydantic** - Data validation
- **AsyncPG** - PostgreSQL driver

### Frontend
- **Next.js 15** - React framework
- **React 19** - UI library
- **TypeScript** - Type safety
- **shadcn/ui** - UI components
- **Tailwind CSS** - Styling

### Infrastructure
- **Nginx** - Reverse proxy & load balancer
- **Docker** - Containerization
- **Kubernetes** - Orchestration
- **Minikube** - Local Kubernetes cluster

## 📦 What's Included

- ✅ **Complete CRUD API** with FastAPI
- ✅ **Modern UI** with shadcn/ui components
- ✅ **Database persistence** with PostgreSQL
- ✅ **Reverse proxy** with Nginx
- ✅ **Kubernetes manifests** for deployment
- ✅ **Docker Compose** for local development
- ✅ **Makefile** with 60+ commands
- ✅ **Comprehensive documentation**
- ✅ **Health checks** and probes
- ✅ **Resource limits** and autoscaling ready
- ✅ **TypeScript** throughout
- ✅ **Async/await** patterns

## 🎯 Quick Commands

```bash
# Docker Compose
docker compose up --build         # Start everything
docker compose down               # Stop everything

# Kubernetes (Makefile)
make help                         # Show all commands
make dev                          # Complete setup
make status                       # Check status
make logs-backend                 # View backend logs
make logs-frontend                # View frontend logs
make logs-nginx                   # View nginx logs
make clean                        # Remove everything

# Kubernetes (Scripts)
./k8s/scripts/build-images.sh    # Build Docker images
./k8s/scripts/deploy.sh          # Deploy to K8s
./k8s/scripts/status.sh          # Check status
./k8s/scripts/logs.sh backend    # View logs
./k8s/scripts/cleanup.sh         # Clean up
```

## 📁 Project Structure

```
hello-minikube/
├── backend/               # FastAPI application
│   ├── app/
│   │   ├── main.py       # FastAPI app
│   │   ├── models.py     # Database models
│   │   ├── schemas.py    # Pydantic schemas
│   │   ├── database.py   # Database connection
│   │   └── config.py     # Configuration
│   ├── Dockerfile        # Development
│   └── Dockerfile.prod   # Production
├── frontend/             # Next.js application
│   ├── app/
│   │   ├── page.tsx      # Main page
│   │   └── api/          # API routes
│   ├── components/       # React components
│   ├── Dockerfile        # Development
│   └── Dockerfile.prod   # Production
├── nginx/                # Reverse proxy
│   ├── nginx.conf        # Configuration
│   └── Dockerfile        # Nginx image
├── k8s/                  # Kubernetes manifests
│   ├── scripts/          # Helper scripts
│   └── *.yaml            # K8s resources
├── docs/                 # Documentation
│   ├── README.md         # Docs index
│   ├── QUICK_START.md    # Quick start
│   ├── LOCAL_DEVELOPMENT.md
│   ├── KUBERNETES_DEPLOYMENT.md
│   └── NGINX_INTEGRATION.md
├── compose.yml           # Docker Compose config
├── Makefile              # Make commands
└── README.md             # This file
```

## 🌐 Access Points

### Docker Compose
- **Application**: http://localhost
- **API Docs**: http://localhost/docs
- **API**: http://localhost/api/

### Kubernetes (Minikube)
- **Application**: http://MINIKUBE_IP:30080
- **API Docs**: http://MINIKUBE_IP:30080/docs
- **API**: http://MINIKUBE_IP:30080/api/

Get Minikube IP: `minikube ip` or `make minikube-ip`

## 🚦 Getting Started

### Prerequisites

- Docker Desktop or Docker Engine
- kubectl (Kubernetes CLI)
- Minikube
- Make (optional, but recommended)
- Node.js 20+ (for local frontend development)
- Python 3.12+ (for local backend development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo>
   cd hello-minikube
   ```

2. **Choose your path**:

   **Option A: Docker Compose** (Quickest)
   ```bash
   docker compose up --build
   ```

   **Option B: Kubernetes** (Production-like)
   ```bash
   make dev
   ```

3. **Access the application**
   - Docker Compose: http://localhost
   - Minikube: http://$(minikube ip):30080

## 📖 Learn More

- [Quick Start Guide](docs/QUICK_START.md) - Get started in 5 minutes
- [Local Development](docs/LOCAL_DEVELOPMENT.md) - Daily workflow
- [Kubernetes Guide](docs/KUBERNETES_DEPLOYMENT.md) - Architecture & deployment
- [Nginx Integration](docs/NGINX_INTEGRATION.md) - Proxy configuration

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

## 🆘 Need Help?

1. Check the [Quick Start Guide](docs/QUICK_START.md)
2. Review [Local Development Guide](docs/LOCAL_DEVELOPMENT.md)
3. Run `make help` to see all available commands
4. Check logs: `make logs-backend` or `make logs-frontend`
5. View status: `make status`

## ⭐ Features Highlight

- **Production Ready**: Health checks, resource limits, graceful shutdown
- **Developer Friendly**: Hot reload, easy debugging, comprehensive docs
- **Scalable**: Horizontal pod autoscaling ready
- **Secure**: Non-root containers, secrets management
- **Observable**: Logging, health endpoints, status monitoring
- **Modern Stack**: Latest versions of FastAPI, Next.js, React
- **Type Safe**: TypeScript frontend, Pydantic backend
- **Well Documented**: Comprehensive guides and inline comments

---

Built with ❤️ using FastAPI, Next.js, PostgreSQL, and Kubernetes

Happy coding! 🚀

