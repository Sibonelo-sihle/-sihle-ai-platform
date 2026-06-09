# 🎉 Sihle AI Platform - Complete Debug & Deployment Suite

## ✅ What's Been Delivered

I've created a **complete, production-ready debugging and deployment solution** for your Sihle AI Platform. Here's what you have:

---

## 📚 Documentation Created (READ THESE FIRST!)

### 🎯 **START HERE**
- **README_DEPLOYMENT.md** ← Start with this file for quick overview
- **FILE_MANIFEST.md** ← Complete file listing and reading order

### 📖 Core Guides
| Guide | Purpose | Time |
|-------|---------|------|
| **SETUP_GUIDE.md** | Prerequisites, installation, all commands | 10 min |
| **DEBUG_GUIDE.md** | Common issues, solutions, testing | 10 min |
| **DEPLOYMENT_GUIDE.md** | Docker, K8s, CI/CD procedures | 15 min |
| **K8S_TROUBLESHOOTING.md** | Kubernetes issue diagnosis matrix | Reference |

---

## ⚙️ Kubernetes Configuration Files

**Production-ready manifests with:**
- ✅ 2 replicas for high availability
- ✅ Auto-scaling (2-10 pods based on CPU/memory)
- ✅ Health checks (liveness & readiness probes)
- ✅ Resource limits (CPU: 500m, Memory: 512Mi)
- ✅ LoadBalancer service
- ✅ HTTPS with ingress
- ✅ Persistent storage support
- ✅ Network policies
- ✅ Pod disruption budget

**Files:**
- `deployment.yaml` - Main deployment
- `service.yaml` - LoadBalancer
- `ingress.yaml` - HTTPS/TLS endpoint
- `hpa.yaml` - Auto-scaling
- `advanced-config.yaml` - ConfigMap, Secrets, NetworkPolicy, PVC, PDB

---

## 🚀 Deployment Scripts

### One-Command Deployment
- **deploy.sh** (Linux/Mac) - Fully automated deployment
- **deploy.bat** (Windows) - Fully automated deployment

Both scripts:
- Build Docker image
- Push to registry
- Create Kubernetes namespace
- Apply all manifests
- Wait for rollout
- Show service info

---

## 🔄 CI/CD Pipeline

**.github/workflows/cd.yml** - Complete GitHub Actions pipeline:

1. **Build & Test Stage**
   - Install dependencies
   - Run linting
   - Run tests

2. **Docker Build Stage**
   - Build and push image to registry
   - Tag with git commit SHA
   - Support for main/develop branches

3. **Deploy to Kubernetes** (main branch only)
   - Update deployment with new image
   - Wait for rollout
   - Verify deployment

4. **Auto-Rollback**
   - Automatically rollback if deployment fails

---

## 🧪 Diagnostic Tools

### Quick Health Check Scripts
- **diagnose.sh** (Linux/Mac) - Comprehensive environment check
- **diagnose.bat** (Windows) - Comprehensive environment check

Checks:
- ✓ Node.js, npm, git installed
- ✓ Project structure
- ✓ Port availability
- ✓ Docker/Kubernetes installed
- ✓ File permissions
- ✓ Syntax validation
- ✓ All dependencies

---

## 🎯 Quick Start (Choose Your Path)

### Option 1: Local Development
```bash
npm install
npm run dev
# App runs at http://localhost:3000
```

### Option 2: Docker
```bash
docker build -t sihle-ai-platform .
docker run -p 3000:3000 sihle-ai-platform
```

### Option 3: Kubernetes (Automated - Recommended)
```bash
# Linux/Mac
bash deploy.sh

# Windows
deploy.bat
```

### Option 4: Kubernetes (Manual)
```bash
kubectl create namespace sihle-ai
kubectl apply -f deployment.yaml -n sihle-ai
kubectl apply -f service.yaml -n sihle-ai
kubectl apply -f hpa.yaml -n sihle-ai
```

---

## 🛠️ Essential Commands Reference

### npm Commands
```bash
npm install       # Install dependencies
npm start         # Start production server
npm run dev       # Start with file watching
```

### Docker Commands
```bash
docker build -t sihle-ai-platform .
docker tag sihle-ai-platform <registry>/sihle-ai-platform:latest
docker push <registry>/sihle-ai-platform:latest
```

### Kubernetes Commands
```bash
# Deploy
kubectl apply -f deployment.yaml -n sihle-ai

# Check status
kubectl get pods -n sihle-ai
kubectl logs -f deployment/sihle-ai-platform -n sihle-ai

# Debug
kubectl describe pod <pod-name> -n sihle-ai
kubectl exec -it <pod-name> -n sihle-ai -- /bin/sh

# Update
kubectl set image deployment/sihle-ai-platform \
  sihle-ai-app=<new-image>:tag \
  -n sihle-ai

# Rollback
kubectl rollout undo deployment/sihle-ai-platform -n sihle-ai
```

---

## 📋 Pre-Deployment Checklist

Before deploying to production, verify:

- [ ] npm install works without errors
- [ ] npm start works locally
- [ ] Docker image builds successfully
- [ ] Container runs and responds on localhost
- [ ] Run diagnose.sh/diagnose.bat passes all checks
- [ ] Docker image pushed to registry
- [ ] deployment.yaml updated with correct image URL
- [ ] kubectl configured and cluster accessible
- [ ] GitHub Secrets configured (for CI/CD):
  - [ ] DOCKER_USERNAME
  - [ ] DOCKER_PASSWORD
  - [ ] KUBE_CONFIG

---

## 🔐 GitHub Secrets Setup (CI/CD)

Required for automated deployment:

1. **DOCKER_USERNAME** - Your Docker Hub username
2. **DOCKER_PASSWORD** - Docker Hub token (NOT password!)
   - Get from: https://hub.docker.com/settings/security
3. **KUBE_CONFIG** - Base64-encoded kubectl config
   ```bash
   cat ~/.kube/config | base64 -w 0
   # Copy entire output to secret
   ```

---

## 📊 Complete File Listing

### Documentation (7 files)
```
README_DEPLOYMENT.md        ← START HERE
FILE_MANIFEST.md
SETUP_GUIDE.md
DEBUG_GUIDE.md
DEPLOYMENT_GUIDE.md
K8S_TROUBLESHOOTING.md
THIS FILE (INDEX.md)
```

### Kubernetes (5 files)
```
deployment.yaml             (Main deployment)
service.yaml               (LoadBalancer)
ingress.yaml              (HTTPS/TLS)
hpa.yaml                  (Auto-scaling)
advanced-config.yaml      (ConfigMap, Secrets, etc.)
```

### Scripts (4 files)
```
deploy.sh                 (Linux/Mac deployment)
deploy.bat               (Windows deployment)
diagnose.sh             (Linux/Mac diagnostics)
diagnose.bat            (Windows diagnostics)
```

### CI/CD (1 file)
```
.github/workflows/cd.yml  (GitHub Actions pipeline)
```

---

## 🎓 Recommended Reading Order

### Day 1 (30 minutes)
1. Read: **README_DEPLOYMENT.md** (5 min)
2. Read: **SETUP_GUIDE.md** (10 min)
3. Run: `diagnose.sh` or `diagnose.bat` (2 min)
4. Try: `npm install && npm run dev` (5 min)

### Day 2 (1 hour)
1. Read: **DEPLOYMENT_GUIDE.md** (20 min)
2. Build: `docker build -t sihle-ai-platform .` (10 min)
3. Test: `docker run -p 3000:3000 sihle-ai-platform` (5 min)
4. Review: `deployment.yaml` and `service.yaml` (10 min)

### Day 3 (1 hour)
1. Deploy: `kubectl apply -f deployment.yaml -n sihle-ai` (10 min)
2. Monitor: `kubectl get pods -n sihle-ai -w` (10 min)
3. Test: `kubectl port-forward svc/... 3000:80` (5 min)
4. Setup: GitHub Secrets for CI/CD (20 min)

---

## 🚨 If Something Goes Wrong

### Quick Fixes
1. **Pod not starting?**
   - Check: `kubectl logs <pod-name> -n sihle-ai`
   - See: **K8S_TROUBLESHOOTING.md**

2. **npm install failing?**
   - See: **DEBUG_GUIDE.md** section "npm install fails"

3. **Docker build failing?**
   - See: **DEBUG_GUIDE.md** section "Docker build fails"

4. **Need help debugging?**
   - Run: `diagnose.sh` or `diagnose.bat`
   - Read: **K8S_TROUBLESHOOTING.md**

---

## 🎯 Key Features You're Getting

✅ **High Availability**
- 2 replicas by default
- Auto-scaling to 10 pods during high load

✅ **Production Ready**
- Health checks (liveness & readiness probes)
- Resource limits to prevent runaway pods
- Graceful shutdown handling
- Rolling updates with automatic rollback

✅ **Security**
- Network policies to restrict traffic
- Secrets management
- RBAC support (configure in K8s)

✅ **Observability**
- Pod disruption budgets
- Detailed logging
- Event tracking
- Metrics collection ready

✅ **Easy Deployment**
- One-command deployment scripts
- Automated GitHub Actions pipeline
- Simple manual deployment fallback

✅ **Persistent Data**
- Optional PersistentVolumeClaim support
- Database directory mounting
- Upload directory persistence

---

## 💡 Pro Tips

1. **Always start with local testing**
   ```bash
   npm install && npm run dev
   ```

2. **Test Docker locally before pushing**
   ```bash
   docker build -t sihle-ai-platform .
   docker run -p 3000:3000 sihle-ai-platform
   ```

3. **Use port-forward to test K8s without Ingress**
   ```bash
   kubectl port-forward svc/sihle-ai-platform 3000:80 -n sihle-ai
   ```

4. **Check logs first when debugging**
   ```bash
   kubectl logs -f deployment/sihle-ai-platform -n sihle-ai
   ```

5. **Scale down to 1 replica for troubleshooting**
   ```bash
   kubectl scale deployment/sihle-ai-platform --replicas=1 -n sihle-ai
   ```

---

## 📞 Support Resources

### Official Documentation
- Node.js: https://nodejs.org/
- Express: https://expressjs.com/
- Docker: https://docs.docker.com/
- Kubernetes: https://kubernetes.io/docs/

### Your Documentation
- SETUP_GUIDE.md - Full command reference
- DEBUG_GUIDE.md - Common issues & solutions
- K8S_TROUBLESHOOTING.md - Kubernetes diagnostic matrix

---

## 🎉 You're All Set!

You now have:
- ✅ Complete debugging guides
- ✅ Production-ready Kubernetes manifests
- ✅ Automated deployment scripts
- ✅ Full CI/CD pipeline
- ✅ Diagnostic tools
- ✅ Troubleshooting guides

**Next Step:** Open **README_DEPLOYMENT.md** for a quick overview of everything!

---

**Created with ❤️ using Copilot CLI**
*Last Updated: 2026-06-02*
