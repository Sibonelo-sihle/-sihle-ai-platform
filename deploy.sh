#!/bin/bash

# Sihle AI Platform - Kubernetes Deployment Script

set -e

NAMESPACE="sihle-ai"
APP_NAME="sihle-ai-platform"
REGISTRY="${REGISTRY:-docker.io}"
IMAGE_NAME="$REGISTRY/$APP_NAME:latest"

echo "🚀 Sihle AI Platform - K8s Deployment Script"
echo "================================================"

# Step 1: Build Docker image
echo "📦 Step 1: Building Docker image..."
docker build -t $IMAGE_NAME .

# Step 2: Push to registry
echo "🔼 Step 2: Pushing image to registry..."
docker push $IMAGE_NAME

# Step 3: Create namespace
echo "📋 Step 3: Creating Kubernetes namespace..."
kubectl create namespace $NAMESPACE 2>/dev/null || echo "Namespace already exists"

# Step 4: Deploy resources
echo "⚙️ Step 4: Deploying to Kubernetes..."
kubectl apply -f deployment.yaml -n $NAMESPACE
kubectl apply -f service.yaml -n $NAMESPACE
kubectl apply -f hpa.yaml -n $NAMESPACE
kubectl apply -f ingress.yaml -n $NAMESPACE

# Step 5: Wait for deployment
echo "⏳ Step 5: Waiting for deployment to be ready..."
kubectl rollout status deployment/$APP_NAME -n $NAMESPACE

# Step 6: Get service info
echo "✅ Deployment complete!"
echo "================================================"
echo "📌 Service Information:"
kubectl get svc -n $NAMESPACE
echo ""
echo "📌 Pod Status:"
kubectl get pods -n $NAMESPACE
echo ""
echo "📌 View logs:"
echo "   kubectl logs -f deployment/$APP_NAME -n $NAMESPACE"
