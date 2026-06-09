# Sihle AI Platform - Debugging Checklist

## 🔍 Common Issues & Solutions

### 1. **npm install fails**
```bash
# Clear npm cache
npm cache clean --force

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install

# Check for conflicting versions
npm list

# Update packages safely
npm update
```

### 2. **Port 3000 already in use**
```bash
# Find process using port 3000
lsof -i :3000                    # macOS/Linux
netstat -ano | findstr :3000     # Windows

# Kill the process
kill -9 <PID>                    # macOS/Linux
taskkill /PID <PID> /F          # Windows

# Or use a different port
PORT=3001 npm start
```

### 3. **Static files not loading (HTML/CSS/JS)**
- Ensure `uploads/public/` directory exists with `index.html` and `dashboard.html`
- Check file permissions: `chmod 644 uploads/public/*`
- Verify path in server.js: `express.static(staticDir)`
- Test with: `curl http://localhost:3000/`

### 4. **SQLite database issues**
```bash
# Check database file exists
ls -la database/

# Restore permissions
chmod 644 database/*.db

# Verify database integrity
sqlite3 database/sihle.db ".integrity_check"
```

### 5. **Module not found errors**
```bash
# Check exact package name and version
npm search <package-name>

# Install specific version
npm install package@1.2.3

# Verify installation
npm list package-name
```

### 6. **CORS errors in console**
- Check `cors()` middleware in server.js
- Add CORS config if needed:
```javascript
app.use(cors({
  origin: ['http://localhost:3000', 'https://yourdomain.com'],
  credentials: true
}));
```

### 7. **Environment variables not loading**
```bash
# Verify .env file exists
cat .env

# Check dotenv is loaded before routes
# In server.js, ensure: dotenv.config() is at top

# Verify env var is accessible
console.log(process.env.PORT)
```

### 8. **Docker build fails**
```bash
# Check Dockerfile syntax
docker build --no-cache -t app:test .

# View full build output
docker build -t app:test . --progress=plain

# Check Node version compatibility
docker run node:20-alpine node --version
```

### 9. **Container crashes on startup**
```bash
# Run with interactive shell to see errors
docker run -it -p 3000:3000 app:test

# Check logs
docker logs <container-id>

# Inspect container
docker inspect <container-id>
```

### 10. **Kubernetes pod not starting**
```bash
kubectl describe pod <pod-name> -n sihle-ai
kubectl logs <pod-name> -n sihle-ai
kubectl events -n sihle-ai
```

---

## 🧪 Testing Commands

### Local Testing
```bash
# Test server startup
npm start

# Test in dev mode with file watching
npm run dev

# Test API endpoint
curl http://localhost:3000/
curl http://localhost:3000/api/ai

# Test static files
curl http://localhost:3000/dashboard.html
```

### Docker Testing
```bash
# Build image
docker build -t sihle-ai:test .

# Run container
docker run -p 3000:3000 sihle-ai:test

# Test from another terminal
curl http://localhost:3000/

# Stop container
docker ps
docker stop <container-id>
```

### Kubernetes Testing
```bash
# Get pod logs
kubectl logs -f deployment/sihle-ai-platform -n sihle-ai

# Port forward to test locally
kubectl port-forward svc/sihle-ai-platform 3000:80 -n sihle-ai
# Then: curl http://localhost:3000/

# Shell into pod
kubectl exec -it <pod-name> -n sihle-ai -- /bin/sh

# Check pod resources
kubectl top pods -n sihle-ai
```

---

## 📊 Debugging Output Analysis

### Check these when debugging:
- **Exit codes**: 0 = success, non-zero = error
- **Log timestamps**: Identify when issues occur
- **Stack traces**: Show error location
- **Resource limits**: Check if pod is OOMKilled
- **Image pull errors**: Registry access issues

### Useful kubectl commands
```bash
# Get all resources in namespace
kubectl get all -n sihle-ai

# Watch deployment
kubectl get deployment/sihle-ai-platform -n sihle-ai -w

# Get detailed status
kubectl describe deployment/sihle-ai-platform -n sihle-ai

# View previous pod logs (if crashed)
kubectl logs <pod-name> -n sihle-ai --previous

# Check events
kubectl get events -n sihle-ai --sort-by=.metadata.creationTimestamp
```

---

## 🛠️ Quick Debugging Script

Run this in your repo root to check everything:

```bash
#!/bin/bash

echo "=== Sihle AI Platform Debug Check ==="
echo ""
echo "1. Node version:"
node --version
echo ""
echo "2. npm version:"
npm --version
echo ""
echo "3. Dependencies installed:"
npm list --depth=0
echo ""
echo "4. Check server.js:"
head -20 server.js
echo ""
echo "5. Check required directories:"
ls -la uploads/ || echo "⚠️  uploads/ not found"
ls -la database/ || echo "⚠️  database/ not found"
echo ""
echo "6. Environment variables:"
cat .env || echo "⚠️  .env not found"
echo ""
echo "7. Try starting server (Ctrl+C to stop):"
timeout 5 npm start || true
```

Save as `debug.sh`, then run: `bash debug.sh`
