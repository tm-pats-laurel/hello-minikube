#!/bin/bash

# Script to clean up all Kubernetes resources
set -e

echo "🧹 Cleaning up Kubernetes resources..."

NAMESPACE="hello-minikube"

# Ask for confirmation
read -p "⚠️  This will delete all resources in namespace '$NAMESPACE'. Continue? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]
then
    echo "❌ Cleanup cancelled."
    exit 1
fi

echo "🗑️  Deleting namespace and all resources..."
kubectl delete namespace $NAMESPACE --ignore-not-found=true

echo "⏳ Waiting for namespace to be deleted..."
kubectl wait --for=delete namespace/$NAMESPACE --timeout=60s 2>/dev/null || true

echo ""
echo "✅ Cleanup complete!"
echo ""
echo "💡 To start fresh, run:"
echo "   ./k8s/scripts/build-images.sh"
echo "   ./k8s/scripts/deploy.sh"

