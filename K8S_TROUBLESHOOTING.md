# Kubernetes Troubleshooting Matrix

## 🎯 Quick Diagnosis

Use this matrix to find solutions quickly. Choose your issue category and follow the steps.

---

## 1️⃣ Pod Issues

### Pod Status: `Pending`
**Cause**: Pod waiting to be scheduled
```bash
# Check events
kubectl describe pod <pod-name> -n sihle-ai

# Check node resources
kubectl top nodes
kubectl describe nodes

# Possible solutions:
# - Not enough CPU/memory on nodes
# - Node taint/toleration mismatch
# - PVC not available
```

### Pod Status: `CrashLoopBackOff`
**Cause**: Container keeps crashing
```bash
# Check logs
kubectl logs <pod-name> -n sihle-ai

# Check previous logs (if available)
kubectl logs <pod-name> -n sihle-ai --previous

# Common causes:
# - Application errors (check logs)
# - Missing environment variables
# - Database connection issues
# - Port already in use
```

### Pod Status: `ImagePullBackOff`
**Cause**: Cannot pull Docker image
```bash
# Check image URL
kubectl describe pod <pod-name> -n sihle-ai | grep Image

# Possible solutions:
# - Image doesn't exist in registry
# - Registry credentials invalid
# - Image URL typo in deployment.yaml
# - Image not pushed to registry yet

# Fix:
kubectl set image deployment/sihle-ai-platform \
  sihle-ai-app=<correct-image>:tag \
  -n sihle-ai
```

### Pod Status: `OOMKilled`
**Cause**: Out of memory
```bash
# Check memory usage
kubectl top pods -n sihle-ai

# Increase memory limit in deployment.yaml:
# limits:
#   memory: "1Gi"  # Increase from 512Mi

# Reapply:
kubectl apply -f deployment.yaml -n sihle-ai
```

---

## 2️⃣ Deployment Issues

### Deployment shows `0/2 ready`
```bash
# Check pod status
kubectl get pods -n sihle-ai

# Check recent events
kubectl get events -n sihle-ai --sort-by='.lastTimestamp'

# Check rollout status
kubectl rollout status deployment/sihle-ai-platform -n sihle-ai
```

### Deployment stuck in rollout
```bash
# Cancel current rollout
kubectl rollout undo deployment/sihle-ai-platform -n sihle-ai

# Check logs of new pods
kubectl logs -f deployment/sihle-ai-platform -n sihle-ai --tail=50
```

### Readiness probe failing
**Cause**: App not responding to health checks
```bash
# Check probe configuration in deployment.yaml
# readinessProbe should match your app's health endpoint

# Test endpoint from pod:
kubectl exec -it <pod-name> -n sihle-ai -- sh
curl http://localhost:3000/    # If / is the health endpoint

# Fix: Increase initialDelaySeconds or adjust path
```

---

## 3️⃣ Service & Network Issues

### Service has no Endpoints
```bash
# Check selector matches pod labels
kubectl get svc sihle-ai-platform -n sihle-ai -o yaml | grep selector
kubectl get pods -n sihle-ai --show-labels

# If selectors don't match, pods won't be endpoints
```

### Cannot reach service from outside cluster
```bash
# Check service type
kubectl get svc -n sihle-ai

# For LoadBalancer, check external IP
kubectl get svc sihle-ai-platform -n sihle-ai
# Wait for EXTERNAL-IP to be assigned

# Test from local machine
curl http://<EXTERNAL-IP>
```

### Port forwarding not working
```bash
# Check if port is available locally
lsof -i :3000  # Check if port 3000 in use

# Try different port
kubectl port-forward svc/sihle-ai-platform 8080:80 -n sihle-ai
# Then: curl http://localhost:8080
```

---

## 4️⃣ Storage Issues

### Pod can't write to volume
```bash
# Check PVC status
kubectl get pvc -n sihle-ai

# Check if PVC is bound
kubectl describe pvc <pvc-name> -n sihle-ai

# Check pod has volume mount
kubectl describe pod <pod-name> -n sihle-ai | grep -A 5 Mounts

# Fix permissions
kubectl exec <pod-name> -n sihle-ai -- chmod 777 /usr/src/app/uploads
```

### PVC stuck in `Pending`
```bash
# Check storage class exists
kubectl get storageclass

# List available PVs
kubectl get pv

# Create PVC manually if needed
kubectl apply -f advanced-config.yaml -n sihle-ai
```

---

## 5️⃣ Performance Issues

### Slow responses
```bash
# Check resource usage
kubectl top pods -n sihle-ai

# Check if CPU/memory limited
kubectl describe deployment/sihle-ai-platform -n sihle-ai | grep -A 5 limits

# Increase resources:
# Edit deployment.yaml resources section
# Increase requests and limits
kubectl apply -f deployment.yaml -n sihle-ai
```

### High CPU usage
```bash
# Check which pod is using CPU
kubectl top pods -n sihle-ai --sort-by=cpu

# Check application logs
kubectl logs <pod-name> -n sihle-ai --tail=100

# Possible causes:
# - Inefficient code
# - Infinite loops
# - Excessive logging
```

---

## 6️⃣ Database Issues

### SQLite errors in logs
```bash
# Check database file exists
kubectl exec <pod-name> -n sihle-ai -- ls -la /usr/src/app/database/

# Check if writable
kubectl exec <pod-name> -n sihle-ai -- stat /usr/src/app/database/sihle.db

# Backup and verify database
kubectl exec <pod-name> -n sihle-ai -- sqlite3 database/sihle.db ".integrity_check"
```

### Database locked errors
```bash
# Multiple pods accessing same database
# Solutions:
# 1. Use PostgreSQL instead of SQLite
# 2. Use distributed lock mechanism
# 3. Ensure only one pod can write

# For immediate fix: scale to 1 replica
kubectl scale deployment/sihle-ai-platform --replicas=1 -n sihle-ai
```

---

## 7️⃣ Rolling Update Issues

### Old pods not terminating
```bash
# Check termination grace period
kubectl describe deployment/sihle-ai-platform -n sihle-ai

# Force delete pod if needed
kubectl delete pod <pod-name> -n sihle-ai --grace-period=0 --force

# Adjust terminationGracePeriodSeconds in deployment.yaml if needed
```

### New image version not deploying
```bash
# Check image pull policy
# Should be 'Always' for latest tag

# Force image pull
kubectl rollout restart deployment/sihle-ai-platform -n sihle-ai

# Or manually set image
kubectl set image deployment/sihle-ai-platform \
  sihle-ai-app=<registry>/sihle-ai-platform:new-tag \
  -n sihle-ai --record
```

---

## 8️⃣ Security Issues

### Unauthorized access to pod
```bash
# Check pod security policy
kubectl get psp

# View pod security context
kubectl get pod <pod-name> -n sihle-ai -o yaml | grep -A 10 securityContext
```

### Network policy blocking traffic
```bash
# Check network policies
kubectl get networkpolicies -n sihle-ai

# Temporarily disable to test
kubectl delete networkpolicy sihle-ai-network-policy -n sihle-ai

# Re-apply and fix
kubectl apply -f advanced-config.yaml -n sihle-ai
```

---

## 9️⃣ Monitoring & Logging

### View real-time logs
```bash
# Follow logs from all pods
kubectl logs -f deployment/sihle-ai-platform -n sihle-ai

# Follow from specific pod
kubectl logs -f <pod-name> -n sihle-ai

# Last 100 lines
kubectl logs <pod-name> -n sihle-ai --tail=100

# Since specific time
kubectl logs <pod-name> -n sihle-ai --since=10m
```

### Check events
```bash
# All events in namespace
kubectl get events -n sihle-ai --sort-by='.lastTimestamp'

# Watch events live
kubectl get events -n sihle-ai -w

# Events for specific resource
kubectl describe deployment/sihle-ai-platform -n sihle-ai
```

### Shell into pod
```bash
# Interactive shell
kubectl exec -it <pod-name> -n sihle-ai -- /bin/sh

# Run single command
kubectl exec <pod-name> -n sihle-ai -- ls -la /usr/src/app
```

---

## 🔟 Common Solutions

### Reset deployment
```bash
# Delete and recreate
kubectl delete deployment sihle-ai-platform -n sihle-ai
kubectl apply -f deployment.yaml -n sihle-ai
```

### Restart pods
```bash
# Rolling restart
kubectl rollout restart deployment/sihle-ai-platform -n sihle-ai

# Check status
kubectl rollout status deployment/sihle-ai-platform -n sihle-ai
```

### Scale pods
```bash
# Scale to specific replicas
kubectl scale deployment/sihle-ai-platform --replicas=3 -n sihle-ai

# View new replicas
kubectl get pods -n sihle-ai
```

### Update deployment
```bash
# Apply new config
kubectl apply -f deployment.yaml -n sihle-ai

# Wait for rollout
kubectl rollout status deployment/sihle-ai-platform -n sihle-ai
```

### Rollback deployment
```bash
# Undo last change
kubectl rollout undo deployment/sihle-ai-platform -n sihle-ai

# Rollback to specific revision
kubectl rollout history deployment/sihle-ai-platform -n sihle-ai
kubectl rollout undo deployment/sihle-ai-platform --to-revision=2 -n sihle-ai
```

---

## 📋 Useful Commands Reference

```bash
# Check health
kubectl get all -n sihle-ai

# Detailed debugging
kubectl describe deployment/sihle-ai-platform -n sihle-ai
kubectl describe pod <pod-name> -n sihle-ai

# View YAML
kubectl get deployment/sihle-ai-platform -n sihle-ai -o yaml

# Watch resources
kubectl get pods -n sihle-ai -w

# Check metrics
kubectl top pods -n sihle-ai
kubectl top nodes

# Port forward
kubectl port-forward svc/sihle-ai-platform 3000:80 -n sihle-ai
```

---

## 🎯 Decision Tree

```
Problem: Pod not starting?
├─ Status: Pending?
│  └─ Check: kubectl describe pod <pod> | grep -A 5 "Events:"
├─ Status: CrashLoopBackOff?
│  └─ Check: kubectl logs <pod> --previous
├─ Status: ImagePullBackOff?
│  └─ Fix: kubectl set image deployment/... <correct-image>
└─ Other status?
   └─ Check: kubectl get events -n sihle-ai --sort-by='.lastTimestamp'

Problem: Service not accessible?
├─ Has Endpoints?
│  └─ Check: kubectl get endpoints -n sihle-ai
├─ Service running?
│  └─ Check: kubectl get svc -n sihle-ai
└─ Network policy blocking?
   └─ Check: kubectl get networkpolicies -n sihle-ai

Problem: Performance issues?
├─ High CPU?
│  └─ Check: kubectl top pods -n sihle-ai --sort-by=cpu
├─ High memory?
│  └─ Check: kubectl top pods -n sihle-ai --sort-by=memory
└─ Slow responses?
   └─ Check: kubectl logs -f <pod> | grep "duration\|latency\|slow"
```

---

Need more help? Check these files:
- **DEBUG_GUIDE.md** - Detailed issue solutions
- **DEPLOYMENT_GUIDE.md** - Deployment procedures
- **SETUP_GUIDE.md** - Command reference
