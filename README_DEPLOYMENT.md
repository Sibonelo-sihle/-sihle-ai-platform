# 🚀 Sihle AI Platform - Quick Reference

## What I've Created for You

### 📋 Documentation Files
1. **SETUP_GUIDE.md** - Complete setup instructions (prerequisites, quick start, all commands)
2. **DEBUG_GUIDE.md** - Common issues, debugging commands, and troubleshooting
3. **DEPLOYMENT_GUIDE.md** - Detailed deployment procedures (Docker, K8s, CI/CD)

### ⚙️ Kubernetes Configuration Files
1. **deployment.yaml** - Main app deployment (2 replicas, health checks, resource limits)
2. **service.yaml** - LoadBalancer service to expose the app
3. **ingress.yaml** - HTTPS ingress configuration (requires nginx-ingress + cert-manager)
4. **hpa.yaml** - Horizontal Pod Autoscaler (2-10 replicas based on CPU/memory)
5. **advanced-config.yaml** - ConfigMap, Secrets, NetworkPolicy, PersistentVolumeClaim, PodDisruptionBudget

### 🔄 CI/CD Pipeline
1. **.github/workflows/cd.yml** - Complete GitHub Actions pipeline:
   - ✅ Build & test on every push
   - 🐳 Build & push Docker image to registry
   - ☸️ Auto-deploy to Kubernetes (main branch only)
   - 🔄 Auto-rollback on failure

### 🎯 Deployment Scripts
1. **deploy.sh** - Linux/Mac one-command deployment
2. **deploy.bat** - Windows one-command deployment

---

## ⚡ Quick Start (Choose One)

### Option 1: Local Development
```bash
npm install
npm run dev
# App runs at http://localhost:3000
```

### Option 2: Docker
```bash
docker build -t sihle-ai-platform:latest .
docker run -p 3000:3000 sihle-ai-platform:latest
# App runs at http://localhost:3000
```

### Option 3: Kubernetes (Automated - Linux/Mac)
```bash
bash deploy.sh
```

### Option 4: Kubernetes (Automated - Windows)
```powershell
.\deploy.bat
```

### Option 5: Kubernetes (Manual)
```bash
# 1. Push image to registry
docker tag sihle-ai-platform <registry>/sihle-ai-platform:latest
docker push <registry>/sihle-ai-platform:latest

# 2. Update deployment.yaml with your registry URL

# 3. Deploy
kubectl create namespace sihle-ai
kubectl apply -f deployment.yaml -n sihle-ai
kubectl apply -f service.yaml -n sihle-ai
kubectl apply -f hpa.yaml -n sihle-ai

# 4. Check status
kubectl get pods -n sihle-ai
```

---

## 📊 Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│ GitHub (Source Code)                                    │
└──────────────┬──────────────────────────────────────────┘
               │
               │ Push to main branch
               ▼
┌─────────────────────────────────────────────────────────┐
│ GitHub Actions (CI/CD Pipeline)                         │
│ ┌─────────────────────────────────────────────────────┐ │
│ │ 1. Build & Test (Node.js)                           │ │
│ │ 2. Build Docker Image                               │ │
│ │ 3. Push to Registry (Docker Hub/ECR/GCR)           │ │
│ │ 4. Deploy to Kubernetes                             │ │
│ │ 5. Auto-rollback on failure                         │ │
│ └─────────────────────────────────────────────────────┘ │
└──────────────┬──────────────────────────────────────────┘
               │
               │ Deploy container
               ▼
┌─────────────────────────────────────────────────────────┐
│ Kubernetes Cluster                                      │
│ ┌──────────────────────────────────────────────────────┐│
│ │ Deployment (sihle-ai-platform)                      ││
│ │ ├─ Pod 1 (Node.js Express App)                      ││
│ │ └─ Pod 2 (Node.js Express App)                      ││
│ │                                                       ││
│ │ HPA: Auto-scale 2-10 replicas based on CPU/Memory  ││
│ │                                                       ││
│ │ Service (LoadBalancer) → Pods                       ││
│ │ Ingress (HTTPS) → Service → Pods                    ││
│ └──────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────┘
```

---

## 🔐 Required Secrets (GitHub Actions)

Add these to GitHub Settings → Secrets & Variables → Actions:

```
DOCKER_USERNAME     # Your Docker Hub username
DOCKER_PASSWORD     # Your Docker Hub token (NOT password!)
KUBE_CONFIG        # Base64-encoded kubectl config
```

Get your kubeconfig:
```bash
cat ~/.kube/config | base64 -w 0
# Copy output to KUBE_CONFIG secret
```

---

## 🎯 Next Steps

1. **Read SETUP_GUIDE.md** - Understand the full setup
2. **Try Local Dev** - Run `npm install && npm run dev`
3. **Build Docker** - Run `docker build .`
4. **Push to Registry** - Set up Docker Hub account and push image
5. **Configure Kubernetes** - Update deployment.yaml with your image URL
6. **Deploy** - Run `kubectl apply -f *.yaml`
7. **Set Up CI/CD** - Add GitHub secrets and push to main branch

---

## 🛠️ Key Features

✅ **2 replicas** - High availability by default
✅ **Auto-scaling** - HPA scales 2-10 replicas based on load
✅ **Health checks** - Liveness & readiness probes
✅ **Resource limits** - CPU: 500m, Memory: 512Mi
✅ **Persistent uploads** - Optional PVC for file storage
✅ **CI/CD automation** - Full pipeline with auto-rollback
✅ **HTTPS ready** - Ingress with TLS support
✅ **Network policy** - Restrict pod-to-pod traffic
✅ **Pod disruption budget** - Maintains service during updates

---

## 📚 Documentation Reference

| File | Purpose |
|------|---------|
| SETUP_GUIDE.md | Prerequisites, quick start, all commands |
| DEBUG_GUIDE.md | Troubleshooting, common issues, solutions |
| DEPLOYMENT_GUIDE.md | Step-by-step deployment procedures |
| deployment.yaml | K8s deployment manifest |
| service.yaml | K8s service (LoadBalancer) |
| ingress.yaml | K8s ingress (HTTPS/TLS) |
| hpa.yaml | K8s autoscaling policy |
| advanced-config.yaml | ConfigMap, Secrets, NetworkPolicy, PVC, PDB |
| deploy.sh | Automated deployment (Linux/Mac) |
| deploy.bat | Automated deployment (Windows) |
| .github/workflows/cd.yml | Full CI/CD pipeline |

---

## 🆘 Debugging Quick Links

### Local Issues
→ See DEBUG_GUIDE.md: "Common Issues & Solutions"

### Docker Issues
→ See DEBUG_GUIDE.md: "Docker build fails" / "Container crashes"

### Kubernetes Issues
→ See DEBUG_GUIDE.md: "Kubernetes pod not starting"

### Command Reference
→ See SETUP_GUIDE.md: "Kubernetes Commands"

---

## 🎓 Learning Path

1. Start with SETUP_GUIDE.md - understand the full picture
2. Run locally with `npm run dev` - test your changes
3. Build Docker image - get comfortable with containers
4. Deploy to Kubernetes - understand orchestration
5. Set up GitHub Actions - automate everything
6. Monitor and scale - keep it running smoothly

---

## ✅ Pre-Deployment Checklist

- [ ] npm install works
- [ ] npm run dev works
- [ ] Docker builds successfully
- [ ] Container runs locally
- [ ] Image pushed to registry
- [ ] deployment.yaml updated with correct image URL
- [ ] kubectl is configured
- [ ] Kubernetes cluster is accessible
- [ ] Namespace sihle-ai ready
- [ ] All YAML files valid (run `kubectl apply --dry-run=client -f *.yaml`)
- [ ] GitHub Secrets configured (if using CI/CD)

---

## 🚀 You're Ready!

Everything is set up for:
- ✅ Local development with `npm`
- ✅ Docker containerization
- ✅ Kubernetes deployment
- ✅ Automated CI/CD with GitHub Actions
- ✅ Auto-scaling and monitoring
- ✅ HTTPS with ingress
- ✅ Easy debugging and troubleshooting

Start with SETUP_GUIDE.md and follow the quick start section for your preferred deployment method!
