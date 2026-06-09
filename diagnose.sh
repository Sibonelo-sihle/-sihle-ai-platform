#!/bin/bash

# Sihle AI Platform - Comprehensive Diagnostic Script
# Run this to diagnose issues quickly

set -e

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║  Sihle AI Platform - Comprehensive Diagnostic Checker         ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_pass() {
    echo -e "${GREEN}✓${NC} $1"
}

check_fail() {
    echo -e "${RED}✗${NC} $1"
}

check_warn() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Section 1: Local Environment
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1️⃣  LOCAL ENVIRONMENT CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if command -v node &> /dev/null; then
    NODE_V=$(node --version)
    check_pass "Node.js installed: $NODE_V"
else
    check_fail "Node.js NOT installed"
fi

if command -v npm &> /dev/null; then
    NPM_V=$(npm --version)
    check_pass "npm installed: $NPM_V"
else
    check_fail "npm NOT installed"
fi

if command -v git &> /dev/null; then
    check_pass "Git installed"
else
    check_fail "Git NOT installed"
fi

if [ -f "package.json" ]; then
    check_pass "package.json found"
else
    check_fail "package.json NOT found"
fi

if [ -f ".env" ]; then
    check_pass ".env file exists"
else
    check_warn ".env file missing (create from .env.example)"
fi

if [ -d "node_modules" ]; then
    check_pass "node_modules directory exists"
else
    check_warn "node_modules NOT installed (run: npm install)"
fi

echo ""

# Section 2: Project Structure
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2️⃣  PROJECT STRUCTURE CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

[ -f "server.js" ] && check_pass "server.js found" || check_fail "server.js NOT found"
[ -d "routes" ] && check_pass "routes/ directory found" || check_fail "routes/ NOT found"
[ -d "database" ] && check_pass "database/ directory found" || check_fail "database/ NOT found"
[ -d "uploads" ] && check_pass "uploads/ directory found" || check_fail "uploads/ NOT found"
[ -d "uploads/public" ] && check_pass "uploads/public/ found" || check_warn "uploads/public/ NOT found"
[ -f "Dockerfile" ] && check_pass "Dockerfile found" || check_fail "Dockerfile NOT found"
[ -f "docker-compose.yml" ] && check_pass "docker-compose.yml found" || check_warn "docker-compose.yml NOT found"

echo ""

# Section 3: Port Availability
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "3️⃣  PORT & CONNECTIVITY CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if command -v lsof &> /dev/null; then
    if ! lsof -i :3000 &> /dev/null; then
        check_pass "Port 3000 is available"
    else
        check_warn "Port 3000 is in use"
        echo "       $(lsof -i :3000 | tail -1)"
    fi
else
    check_warn "lsof not available (can't check port 3000)"
fi

if command -v docker &> /dev/null; then
    DOCKER_V=$(docker --version)
    check_pass "Docker installed: $DOCKER_V"
else
    check_warn "Docker NOT installed (needed for container deployment)"
fi

echo ""

# Section 4: Dependencies Check
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "4️⃣  DEPENDENCIES CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -f "package.json" ]; then
    echo "Required packages:"
    grep -E '"(express|cors|dotenv|multer|sqlite3)"' package.json | sed 's/^/  /'
    
    if [ -f "package-lock.json" ]; then
        check_pass "package-lock.json found"
    else
        check_warn "package-lock.json NOT found"
    fi
fi

echo ""

# Section 5: Kubernetes Check
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "5️⃣  KUBERNETES CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if command -v kubectl &> /dev/null; then
    KUBECTL_V=$(kubectl version --client --short 2>/dev/null || echo "unknown")
    check_pass "kubectl installed: $KUBECTL_V"
    
    if kubectl cluster-info &> /dev/null; then
        CLUSTER=$(kubectl cluster-info 2>/dev/null | head -1)
        check_pass "Kubernetes cluster connected: $CLUSTER"
    else
        check_warn "kubectl not connected to cluster"
    fi
else
    check_warn "kubectl NOT installed (needed for K8s deployment)"
fi

[ -f "deployment.yaml" ] && check_pass "deployment.yaml found" || check_warn "deployment.yaml NOT found"
[ -f "service.yaml" ] && check_pass "service.yaml found" || check_warn "service.yaml NOT found"
[ -f "hpa.yaml" ] && check_pass "hpa.yaml found" || check_warn "hpa.yaml NOT found"

echo ""

# Section 6: File Permissions
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "6️⃣  FILE PERMISSIONS CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -w "." ]; then
    check_pass "Current directory is writable"
else
    check_fail "Current directory is NOT writable"
fi

if [ -w "uploads" ] 2>/dev/null; then
    check_pass "uploads/ is writable"
else
    check_warn "uploads/ may not be writable"
fi

if [ -w "database" ] 2>/dev/null; then
    check_pass "database/ is writable"
else
    check_warn "database/ may not be writable"
fi

echo ""

# Section 7: CI/CD Check
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "7️⃣  CI/CD PIPELINE CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ -f ".github/workflows/ci.yml" ]; then
    check_pass ".github/workflows/ci.yml found (CI pipeline)"
else
    check_warn ".github/workflows/ci.yml NOT found"
fi

if [ -f ".github/workflows/cd.yml" ]; then
    check_pass ".github/workflows/cd.yml found (CD pipeline)"
else
    check_warn ".github/workflows/cd.yml NOT found"
fi

echo ""

# Section 8: Documentation Check
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "8️⃣  DOCUMENTATION CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

[ -f "README.md" ] && check_pass "README.md found" || check_warn "README.md NOT found"
[ -f "SETUP_GUIDE.md" ] && check_pass "SETUP_GUIDE.md found" || check_warn "SETUP_GUIDE.md NOT found"
[ -f "DEBUG_GUIDE.md" ] && check_pass "DEBUG_GUIDE.md found" || check_warn "DEBUG_GUIDE.md NOT found"
[ -f "DEPLOYMENT_GUIDE.md" ] && check_pass "DEPLOYMENT_GUIDE.md found" || check_warn "DEPLOYMENT_GUIDE.md NOT found"

echo ""

# Section 9: Quick Test
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "9️⃣  QUICK TESTS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Test: Can we require server.js?
if node -e "require('./package.json')" 2>/dev/null; then
    check_pass "package.json is valid"
else
    check_fail "package.json is INVALID"
fi

# Test: Does server.js have syntax errors?
if [ -f "server.js" ] && node --check server.js 2>/dev/null; then
    check_pass "server.js syntax is valid"
else
    check_warn "server.js may have syntax errors"
fi

echo ""

# Summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 SUMMARY & NEXT STEPS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "✨ For next steps, see:"
echo "   • SETUP_GUIDE.md (Prerequisites & quick start)"
echo "   • DEBUG_GUIDE.md (Troubleshooting & common issues)"
echo "   • DEPLOYMENT_GUIDE.md (Deployment procedures)"
echo ""
echo "🚀 Quick commands to try:"
echo "   npm install        # Install dependencies"
echo "   npm start          # Start server"
echo "   npm run dev        # Start with file watching"
echo "   docker build .     # Build Docker image"
echo ""
