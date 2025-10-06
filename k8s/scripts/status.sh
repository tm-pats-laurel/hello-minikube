#!/bin/bash

# Script to check the status of all resources
NAMESPACE="hello-minikube"

echo "📊 Kubernetes Cluster Status"
echo "================================"
echo ""

echo "🔍 Namespace:"
kubectl get namespace $NAMESPACE 2>/dev/null || echo "Namespace not found"
echo ""

echo "🏗️  Deployments:"
kubectl get deployments -n $NAMESPACE 2>/dev/null || echo "No deployments found"
echo ""

echo "📦 Pods:"
kubectl get pods -n $NAMESPACE -o wide 2>/dev/null || echo "No pods found"
echo ""

echo "🔌 Services:"
kubectl get services -n $NAMESPACE 2>/dev/null || echo "No services found"
echo ""

echo "💾 PersistentVolumeClaims:"
kubectl get pvc -n $NAMESPACE 2>/dev/null || echo "No PVCs found"
echo ""

echo "⚙️  ConfigMaps:"
kubectl get configmaps -n $NAMESPACE 2>/dev/null || echo "No configmaps found"
echo ""

echo "🔐 Secrets:"
kubectl get secrets -n $NAMESPACE 2>/dev/null || echo "No secrets found"
echo ""

echo "🌐 Access Information:"
MINIKUBE_IP=$(minikube ip 2>/dev/null)
if [ -n "$MINIKUBE_IP" ]; then
    echo "   Application (via Nginx): http://$MINIKUBE_IP:30080"
    echo "   Backend API Docs: http://$MINIKUBE_IP:30080/docs"
    echo "   Backend API: http://$MINIKUBE_IP:30080/api/"
else
    echo "   Minikube not running"
fi

