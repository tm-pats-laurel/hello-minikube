#!/bin/bash

# Script to build Docker images in Minikube's Docker environment
# This ensures images are available to Kubernetes without pushing to a registry

set -e

echo "🚀 Building Docker images for Minikube..."

# Get the directory where this script is located (k8s/scripts/)
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
# Project root is two levels up from scripts directory
PROJECT_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"

echo "📁 Project root: $PROJECT_ROOT"

# Configure shell to use Minikube's Docker daemon
echo "🔧 Configuring Docker to use Minikube..."
eval $(minikube docker-env)

echo "🏗️  Building backend image (production)..."
docker build -f "$PROJECT_ROOT/backend/Dockerfile.prod" -t hello-minikube-backend:latest "$PROJECT_ROOT/backend"

echo "🏗️  Building frontend image (production)..."
docker build -f "$PROJECT_ROOT/frontend/Dockerfile.prod" -t hello-minikube-frontend:latest "$PROJECT_ROOT/frontend"

echo "🏗️  Building nginx image..."
docker build -t hello-minikube-nginx:latest "$PROJECT_ROOT/nginx"

echo "✅ Images built successfully!"
echo ""
echo "📦 Available images:"
docker images | grep hello-minikube

echo ""
echo "✨ Done! You can now deploy to Kubernetes with:"
echo "   ./k8s/scripts/deploy.sh"

