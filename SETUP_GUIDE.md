# Sihle AI Platform - Complete Setup & Deployment Guide

## 📋 Prerequisites

### Local Development
- **Node.js**: v18+ (recommended v20)
- **npm**: v9+
- **Git**: v2.30+
- **.env file**: Copy from `.env.example`

### Docker
- **Docker**: v20.10+
- **Docker Compose**: v1.29+

### Kubernetes Deployment
- **kubectl**: v1.24+
- **Kubernetes cluster**: 1.24+ (AWS EKS, GKE, AKS, or self-hosted)
- **Container registry access**: Docker Hub, ECR, GCR, or private registry
- **Ingress controller**: nginx-ingress (optional, for external access)

---

## 🚀 Quick Start

### 1. Local Development (5 minutes)
```bash
# Clone repository
git clone <repo-url>
cd agents-debug-npm-deploy-kubernetes

# Install dependencies
npm install

# Create environment file
cp .env.example .env

# Start development server
npm run dev

# Server runs at http://localhost:3000
```

### 2. Docker Deployment (10 minutes)
```bash
# Build image
docker build -t sihle-ai-platform:latest .

# Run container
docker run -p 3000:3000 sihle-ai-platform:latest

# Test at http://localhost:3000
```

### 3. Kubernetes Deployment (15 minutes)

#### Step A: Push Image to Registry
```bash
# Tag image
docker tag sihle-ai-platform:latest <your-registry>/sihle-ai-platform:latest

# Login to registry
docker login <your-registry>

# Push image
docker push <your-registry>/sihle-ai-platform:latest
```

#### Step B: Update deployment.yaml
Edit `deployment.yaml` and change image:
```yaml
image: <your-registry>/sihle-ai-platform:latest
```

#### Step C: Deploy to Kubernetes
```bash
# Create namespace
kubectl create namespace sihle-ai

# Apply manifests
kubectl apply -f deployment.yaml -n sihle-ai
kubectl apply -f service.yaml -n sihle-ai
kubectl apply -f hpa.yaml -n sihle-ai

# Verify deployment
kubectl get deployments -n sihle-ai
kubectl get pods -n sihle-ai
kubectl get svc -n sihle-ai
```

---

## 📁 Project Structure

```
sihle-ai-platform/
├── server.js                 # Main Express app
├── package.json             # Dependencies & scripts
├── Dockerfile              # Docker build config
├── docker-compose.yml      # Local compose setup
├── deployment.yaml         # K8s deployment manifest
├── service.yaml           # K8s service manifest
├── ingress.yaml          # K8s ingress (optional)
├── hpa.yaml             # K8s auto-scaling
├── deploy.sh            # Linux/Mac deployment script
├── deploy.bat           # Windows deployment script
├── routes/              # API routes
│   ├── ai.js
│   ├── memory.js
│   └── tools.js
├── database/            # SQLite database
│   └── sihle.db
├── uploads/             # User uploads & static files
│   └── public/
│       ├── index.html
│       └── dashboard.html
├── .github/workflows/   # CI/CD workflows
│   ├── ci.yml          # Build & test
│   └── cd.yml          # Docker & K8s deployment
└── .env.example        # Environment template
```

---

## 🔧 Configuration

### Environment Variables (.env)
```bash
NODE_ENV=development
PORT=3000
DATABASE_URL=./database/sihle.db
UPLOAD_DIR=./uploads
```

### For Kubernetes Deployment
```bash
# Create secret for environment variables
kubectl create secret generic app-config \
  --from-literal=NODE_ENV=production \
  --from-literal=PORT=3000 \
  -n sihle-ai
```

---

## 📊 npm Scripts

```bash
npm start       # Start production server
npm run dev     # Start with file watching
npm test        # Run tests (if configured)
npm run lint    # Run linter (if configured)
```

---

## 🐳 Docker Commands

```bash
# Build
docker build -t sihle-ai-platform:latest .

# Run (foreground)
docker run -p 3000:3000 sihle-ai-platform:latest

# Run (background)
docker run -d -p 3000:3000 --name sihle-app sihle-ai-platform:latest

# View logs
docker logs -f sihle-app

# Stop container
docker stop sihle-app

# Clean up
docker rm sihle-app
docker rmi sihle-ai-platform:latest
```

---

## ☸️ Kubernetes Commands

```bash
# View deployments
kubectl get deployments -n sihle-ai
kubectl describe deployment/sihle-ai-platform -n sihle-ai

# View pods
kubectl get pods -n sihle-ai
kubectl describe pod <pod-name> -n sihle-ai

# View services
kubectl get svc -n sihle-ai

# View logs
kubectl logs -f deployment/sihle-ai-platform -n sihle-ai

# Port forward (test locally)
kubectl port-forward svc/sihle-ai-platform 3000:80 -n sihle-ai

# Shell into pod
kubectl exec -it <pod-name> -n sihle-ai -- /bin/sh

# Update deployment image
kubectl set image deployment/sihle-ai-platform \
  sihle-ai-app=<new-image>:tag \
  -n sihle-ai

# Rollout status
kubectl rollout status deployment/sihle-ai-platform -n sihle-ai

# Rollback
kubectl rollout undo deployment/sihle-ai-platform -n sihle-ai

# Scale replicas
kubectl scale deployment/sihle-ai-platform --replicas=5 -n sihle-ai
```

---

## 🔄 CI/CD Pipeline (GitHub Actions)

The `.github/workflows/cd.yml` provides:

1. **Build & Test Phase**
   - Checkout code
   - Install dependencies
   - Run linting & tests

2. **Build Docker Phase**
   - Build Docker image
   - Push to Docker Hub/registry

3. **Deploy Kubernetes Phase** (on main branch only)
   - Configure kubectl
   - Update deployment with new image
   - Wait for rollout
   - Verify deployment

4. **Automatic Rollback** (on failure)
   - Undo deployment if issues detected

### Required Secrets (GitHub Actions)
Set these in GitHub Settings → Secrets:

```
DOCKER_USERNAME       # Docker Hub username
DOCKER_PASSWORD       # Docker Hub token/password
KUBE_CONFIG          # Base64-encoded kubeconfig file
```

Generate kubeconfig base64:
```bash
cat ~/.kube/config | base64 -w 0
```

---

## 🐛 Debugging

See `DEBUG_GUIDE.md` for:
- Common issues & solutions
- Troubleshooting commands
- Testing procedures
- Quick debugging scripts

---

## 📈 Monitoring & Observability

### View Metrics
```bash
kubectl top pods -n sihle-ai
kubectl top nodes

# Watch deployment in real-time
kubectl get deployment/sihle-ai-platform -n sihle-ai -w
```

### Logs
```bash
# Follow logs
kubectl logs -f deployment/sihle-ai-platform -n sihle-ai

# Logs from previous pod (if crashed)
kubectl logs <pod-name> -n sihle-ai --previous

# Logs from specific container
kubectl logs <pod-name> -c sihle-ai-app -n sihle-ai
```

---

## 🛡️ Security Best Practices

1. **Use secrets for sensitive data**
   ```bash
   kubectl create secret generic db-creds \
     --from-literal=password=<secure-pwd> \
     -n sihle-ai
   ```

2. **Use private container registry**
   - Create registry secret
   - Update imagePullSecrets in deployment.yaml

3. **Set resource limits** (already in deployment.yaml)
   - CPU: 500m limit, 250m request
   - Memory: 512Mi limit, 256Mi request

4. **Run as non-root user** (update Dockerfile):
   ```dockerfile
   USER node
   ```

5. **Use NetworkPolicy** (optional):
   ```bash
   kubectl apply -f network-policy.yaml -n sihle-ai
   ```

---

## 📚 Additional Resources

- [Express.js Docs](https://expressjs.com/)
- [Docker Docs](https://docs.docker.com/)
- [Kubernetes Docs](https://kubernetes.io/docs/)
- [GitHub Actions](https://docs.github.com/en/actions)

---

## ✅ Deployment Checklist

- [ ] Node.js and npm installed locally
- [ ] npm install runs without errors
- [ ] npm start works locally
- [ ] Docker image builds successfully
- [ ] Container runs and responds to requests
- [ ] Image pushed to registry
- [ ] deployment.yaml image URL updated
- [ ] kubectl configured and accessible
- [ ] Namespace created
- [ ] All YAML files applied successfully
- [ ] Pods are running
- [ ] Service is accessible
- [ ] GitHub Secrets configured (if using CI/CD)

---

## 🆘 Getting Help

1. Check `DEBUG_GUIDE.md` for common issues
2. Review logs: `kubectl logs -f deployment/sihle-ai-platform -n sihle-ai`
3. Describe resources: `kubectl describe deployment/sihle-ai-platform -n sihle-ai`
4. Check events: `kubectl get events -n sihle-ai`
