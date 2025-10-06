#!/bin/bash

# Script to deploy the full stack to Kubernetes
set -e

echo "🚀 Deploying to Kubernetes..."

# Get the directory where this script is located (k8s/scripts/)
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
# K8s manifests are in the parent directory (k8s/)
K8S_DIR="$(dirname "$SCRIPT_DIR")"

NAMESPACE="hello-minikube"

echo "📝 Creating namespace..."
kubectl apply -f "$K8S_DIR/namespace.yaml"

echo "⚙️  Creating ConfigMap and Secret..."
kubectl apply -f "$K8S_DIR/configmap.yaml"
kubectl apply -f "$K8S_DIR/secret.yaml"

echo "💾 Creating PersistentVolumeClaim..."
kubectl apply -f "$K8S_DIR/postgres-pvc.yaml"

echo "🗄️  Deploying PostgreSQL..."
kubectl apply -f "$K8S_DIR/postgres-deployment.yaml"

echo "⏳ Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=ready pod -l app=postgres -n $NAMESPACE --timeout=120s || {
    echo "❌ PostgreSQL failed to start. Checking logs..."
    kubectl logs -n $NAMESPACE -l app=postgres --tail=50
    exit 1
}

echo "🐍 Deploying Backend..."
kubectl apply -f "$K8S_DIR/backend-deployment.yaml"

echo "⏳ Waiting for Backend to be ready..."
kubectl wait --for=condition=ready pod -l app=backend -n $NAMESPACE --timeout=120s || {
    echo "❌ Backend failed to start. Checking logs..."
    kubectl logs -n $NAMESPACE -l app=backend --tail=50
    exit 1
}

echo "⚛️  Deploying Frontend..."
kubectl apply -f "$K8S_DIR/frontend-deployment.yaml"

echo "⏳ Waiting for Frontend to be ready..."
kubectl wait --for=condition=ready pod -l app=frontend -n $NAMESPACE --timeout=180s || {
    echo "❌ Frontend failed to start. Checking logs..."
    kubectl logs -n $NAMESPACE -l app=frontend --tail=100
    echo ""
    echo "Pod status:"
    kubectl get pods -n $NAMESPACE -l app=frontend
    echo ""
    echo "Pod events:"
    kubectl describe pod -n $NAMESPACE -l app=frontend | tail -30
    exit 1
}

echo "🔀 Deploying Nginx reverse proxy..."
kubectl apply -f "$K8S_DIR/nginx-deployment.yaml"

echo "⏳ Waiting for Nginx to be ready..."
kubectl wait --for=condition=ready pod -l app=nginx -n $NAMESPACE --timeout=60s || {
    echo "❌ Nginx failed to start. Checking logs..."
    kubectl logs -n $NAMESPACE -l app=nginx --tail=50
    exit 1
}

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📊 Resource status:"
kubectl get all -n $NAMESPACE

echo ""
echo "🌐 Access the application through Nginx:"
echo ""
MINIKUBE_IP=$(minikube ip)
echo "   Application: http://$MINIKUBE_IP:30080"
echo "   Backend API Docs: http://$MINIKUBE_IP:30080/docs"
echo ""
echo "Or use port-forward:"
echo "   kubectl port-forward -n $NAMESPACE svc/nginx 8080:80"
echo "   Then visit: http://localhost:8080"
echo ""
echo "Or use minikube service:"
echo "   minikube service -n $NAMESPACE nginx --url"

