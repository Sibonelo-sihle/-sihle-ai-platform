# Sihle AI Platform - Deployment & Debugging Guide

## 1. Local Development & Debugging

### Install Dependencies
```bash
npm install
```

### Run Development Mode
```bash
npm run dev    # With file watching
# or
npm start      # Single run
```

### Debug Common Issues

#### Issue: Port 3000 already in use
```bash
# Change PORT in .env
echo "PORT=3001" >> .env
```

#### Issue: Missing modules
```bash
npm install --save <package-name>
npm update
```

#### Issue: Static files not loading
- Ensure `uploads/public/` directory exists
- Check file permissions
- Verify paths in server.js match your file structure

---

## 2. Docker Build & Testing

### Build Docker Image Locally
```bash
docker build -t sihle-ai-platform:latest .
```

### Run Container Locally
```bash
docker run -p 3000:3000 \
  -e NODE_ENV=production \
  --name sihle-ai-app \
  sihle-ai-platform:latest
```

### Test Container
```bash
curl http://localhost:3000/
```

### Push to Registry
```bash
# Tag image
docker tag sihle-ai-platform:latest <registry>/sihle-ai-platform:latest

# Push to registry (Docker Hub, ECR, GCR, etc.)
docker push <registry>/sihle-ai-platform:latest
```

---

## 3. Kubernetes Deployment

### Prerequisites
- Kubectl configured and connected to your cluster
- Container image built and pushed to accessible registry
- Ingress controller installed (nginx-ingress recommended)

### Deploy to Kubernetes

#### Option A: Using kubectl apply
```bash
# Create namespace (optional)
kubectl create namespace sihle-ai

# Deploy all resources
kubectl apply -f kubernetes/ -n sihle-ai
```

#### Option B: Using deployment order
```bash
kubectl apply -f kubernetes/deployment.yaml -n sihle-ai
kubectl apply -f kubernetes/service.yaml -n sihle-ai
kubectl apply -f kubernetes/hpa.yaml -n sihle-ai
kubectl apply -f kubernetes/ingress.yaml -n sihle-ai
```

### Verify Deployment
```bash
# Check deployment status
kubectl get deployments -n sihle-ai
kubectl describe deployment sihle-ai-platform -n sihle-ai

# Check pods
kubectl get pods -n sihle-ai
kubectl logs -f <pod-name> -n sihle-ai

# Check service
kubectl get svc -n sihle-ai

# Check ingress
kubectl get ingress -n sihle-ai
```

### Update Deployment (CI/CD)

#### Update image with new version
```bash
kubectl set image deployment/sihle-ai-platform \
  sihle-ai-app=<registry>/sihle-ai-platform:v1.0.1 \
  -n sihle-ai
```

#### Rollback to previous version
```bash
kubectl rollout undo deployment/sihle-ai-platform -n sihle-ai
```

#### Check rollout history
```bash
kubectl rollout history deployment/sihle-ai-platform -n sihle-ai
```

---

## 4. CI/CD Setup (GitHub Actions Example)

Create `.github/workflows/cd.yml`:

```yaml
name: Build and Deploy to Kubernetes

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Docker Buildx
      uses: docker/setup-buildx-action@v2
    
    - name: Build and push to registry
      uses: docker/build-push-action@v4
      with:
        push: true
        tags: ${{ secrets.REGISTRY }}/sihle-ai-platform:${{ github.sha }}
        registry: ${{ secrets.REGISTRY }}
    
    - name: Deploy to Kubernetes
      if: github.ref == 'refs/heads/main'
      run: |
        mkdir -p $HOME/.kube
        echo "${{ secrets.KUBE_CONFIG }}" | base64 -d > $HOME/.kube/config
        kubectl set image deployment/sihle-ai-platform \
          sihle-ai-app=${{ secrets.REGISTRY }}/sihle-ai-platform:${{ github.sha }} \
          -n sihle-ai
        kubectl rollout status deployment/sihle-ai-platform -n sihle-ai
```

---

## 5. Monitoring & Troubleshooting

### View Pod Logs
```bash
kubectl logs <pod-name> -n sihle-ai
kubectl logs -f <pod-name> -n sihle-ai    # Follow logs
```

### Shell into Pod
```bash
kubectl exec -it <pod-name> -n sihle-ai -- /bin/sh
```

### Check Resource Usage
```bash
kubectl top pods -n sihle-ai
kubectl top nodes
```

### Describe Resources
```bash
kubectl describe pod <pod-name> -n sihle-ai
kubectl describe deployment sihle-ai-platform -n sihle-ai
```

### Debug Events
```bash
kubectl get events -n sihle-ai --sort-by='.lastTimestamp'
```

---

## 6. Environment Variables

Update Kubernetes deployment for environment-specific configs:

```yaml
env:
- name: NODE_ENV
  value: "production"
- name: DATABASE_URL
  valueFrom:
    secretKeyRef:
      name: app-secrets
      key: database-url
```

Create secrets:
```bash
kubectl create secret generic app-secrets \
  --from-literal=database-url=your-database-url \
  -n sihle-ai
```

---

## 7. Persistence & Storage

For persistent uploads, configure PersistentVolumeClaim:

```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: uploads-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
EOF
```

Update deployment to use it:
```yaml
volumes:
- name: uploads
  persistentVolumeClaim:
    claimName: uploads-pvc
```

---

## Troubleshooting Checklist

- [ ] npm dependencies installed locally
- [ ] Code passes basic checks (no syntax errors)
- [ ] Docker image builds successfully
- [ ] Container runs on localhost without errors
- [ ] Image pushed to accessible registry
- [ ] Kubernetes cluster is accessible (kubectl working)
- [ ] Namespace created if using custom namespace
- [ ] Image pull credentials configured if using private registry
- [ ] Ingress controller installed (if using Ingress)
- [ ] Domain/DNS configured (if using Ingress with domain)
