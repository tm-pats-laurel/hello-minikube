#!/bin/bash

# Script to view logs from all services
NAMESPACE="hello-minikube"

SERVICE=$1

if [ -z "$SERVICE" ]; then
    echo "📋 Available services: postgres, backend, frontend, nginx"
    echo ""
    echo "Usage: $0 <service>"
    echo "Example: $0 backend"
    echo ""
    echo "Or follow logs for all services:"
    echo "   kubectl logs -n $NAMESPACE -l app=backend -f"
    exit 1
fi

echo "📜 Showing logs for $SERVICE..."
kubectl logs -n $NAMESPACE -l app=$SERVICE -f

