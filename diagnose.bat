@echo off
REM Sihle AI Platform - Comprehensive Diagnostic Script (Windows)

setlocal enabledelayedexpansion

cls
echo.
echo ╔════════════════════════════════════════════════════════════════╗
echo ║  Sihle AI Platform - Comprehensive Diagnostic Checker         ║
echo ╚════════════════════════════════════════════════════════════════╝
echo.

REM Section 1: Local Environment
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 1️⃣  LOCAL ENVIRONMENT CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

where node >nul 2>nul
if !errorlevel! equ 0 (
    for /f "tokens=*" %%i in ('node --version') do set NODE_V=%%i
    echo [✓] Node.js installed: !NODE_V!
) else (
    echo [✗] Node.js NOT installed
)

where npm >nul 2>nul
if !errorlevel! equ 0 (
    for /f "tokens=*" %%i in ('npm --version') do set NPM_V=%%i
    echo [✓] npm installed: !NPM_V!
) else (
    echo [✗] npm NOT installed
)

where git >nul 2>nul
if !errorlevel! equ 0 (
    echo [✓] Git installed
) else (
    echo [✗] Git NOT installed
)

if exist "package.json" (
    echo [✓] package.json found
) else (
    echo [✗] package.json NOT found
)

if exist ".env" (
    echo [✓] .env file exists
) else (
    echo [⚠] .env file missing ^(create from .env.example^)
)

if exist "node_modules" (
    echo [✓] node_modules directory exists
) else (
    echo [⚠] node_modules NOT installed ^(run: npm install^)
)

echo.

REM Section 2: Project Structure
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 2️⃣  PROJECT STRUCTURE CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist "server.js" (
    echo [✓] server.js found
) else (
    echo [✗] server.js NOT found
)

if exist "routes" (
    echo [✓] routes\ directory found
) else (
    echo [✗] routes\ NOT found
)

if exist "database" (
    echo [✓] database\ directory found
) else (
    echo [✗] database\ NOT found
)

if exist "uploads" (
    echo [✓] uploads\ directory found
) else (
    echo [✗] uploads\ NOT found
)

if exist "uploads\public" (
    echo [✓] uploads\public\ found
) else (
    echo [⚠] uploads\public\ NOT found
)

if exist "Dockerfile" (
    echo [✓] Dockerfile found
) else (
    echo [✗] Dockerfile NOT found
)

if exist "docker-compose.yml" (
    echo [✓] docker-compose.yml found
) else (
    echo [⚠] docker-compose.yml NOT found
)

echo.

REM Section 3: Port & Services
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 3️⃣  PORT ^& CONNECTIVITY CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

netstat -ano | findstr :3000 >nul
if !errorlevel! neq 0 (
    echo [✓] Port 3000 is available
) else (
    echo [⚠] Port 3000 is in use
)

where docker >nul 2>nul
if !errorlevel! equ 0 (
    for /f "tokens=*" %%i in ('docker --version') do set DOCKER_V=%%i
    echo [✓] Docker installed: !DOCKER_V!
) else (
    echo [⚠] Docker NOT installed ^(needed for container deployment^)
)

echo.

REM Section 4: Dependencies Check
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 4️⃣  DEPENDENCIES CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist "package.json" (
    echo Required packages ^(from package.json^):
    findstr /r "express\|cors\|dotenv\|multer\|sqlite3" package.json
    
    if exist "package-lock.json" (
        echo [✓] package-lock.json found
    ) else (
        echo [⚠] package-lock.json NOT found
    )
) else (
    echo [⚠] package.json not found
)

echo.

REM Section 5: Kubernetes Check
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 5️⃣  KUBERNETES CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

where kubectl >nul 2>nul
if !errorlevel! equ 0 (
    for /f "tokens=*" %%i in ('kubectl version --client --short') do set KUBECTL_V=%%i
    echo [✓] kubectl installed: !KUBECTL_V!
    
    kubectl cluster-info >nul 2>nul
    if !errorlevel! equ 0 (
        echo [✓] Kubernetes cluster connected
    ) else (
        echo [⚠] kubectl not connected to cluster
    )
) else (
    echo [⚠] kubectl NOT installed ^(needed for K8s deployment^)
)

if exist "deployment.yaml" (
    echo [✓] deployment.yaml found
) else (
    echo [⚠] deployment.yaml NOT found
)

if exist "service.yaml" (
    echo [✓] service.yaml found
) else (
    echo [⚠] service.yaml NOT found
)

if exist "hpa.yaml" (
    echo [✓] hpa.yaml found
) else (
    echo [⚠] hpa.yaml NOT found
)

echo.

REM Section 6: CI/CD Check
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 6️⃣  CI/CD PIPELINE CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist ".github\workflows\ci.yml" (
    echo [✓] .github\workflows\ci.yml found ^(CI pipeline^)
) else (
    echo [⚠] .github\workflows\ci.yml NOT found
)

if exist ".github\workflows\cd.yml" (
    echo [✓] .github\workflows\cd.yml found ^(CD pipeline^)
) else (
    echo [⚠] .github\workflows\cd.yml NOT found
)

echo.

REM Section 7: Documentation Check
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 7️⃣  DOCUMENTATION CHECK
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist "README.md" (
    echo [✓] README.md found
) else (
    echo [⚠] README.md NOT found
)

if exist "SETUP_GUIDE.md" (
    echo [✓] SETUP_GUIDE.md found
) else (
    echo [⚠] SETUP_GUIDE.md NOT found
)

if exist "DEBUG_GUIDE.md" (
    echo [✓] DEBUG_GUIDE.md found
) else (
    echo [⚠] DEBUG_GUIDE.md NOT found
)

if exist "DEPLOYMENT_GUIDE.md" (
    echo [✓] DEPLOYMENT_GUIDE.md found
) else (
    echo [⚠] DEPLOYMENT_GUIDE.md NOT found
)

echo.

REM Section 8: Quick Tests
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 8️⃣  QUICK TESTS
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if exist "package.json" (
    node -e "require('./package.json')" >nul 2>nul
    if !errorlevel! equ 0 (
        echo [✓] package.json is valid
    ) else (
        echo [✗] package.json is INVALID
    )
)

if exist "server.js" (
    node --check server.js >nul 2>nul
    if !errorlevel! equ 0 (
        echo [✓] server.js syntax is valid
    ) else (
        echo [⚠] server.js may have syntax errors
    )
)

echo.

REM Summary
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo 📋 SUMMARY ^& NEXT STEPS
echo ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
echo.
echo For next steps, see:
echo   • SETUP_GUIDE.md ^(Prerequisites ^& quick start^)
echo   • DEBUG_GUIDE.md ^(Troubleshooting ^& common issues^)
echo   • DEPLOYMENT_GUIDE.md ^(Deployment procedures^)
echo.
echo Quick commands to try:
echo   npm install        # Install dependencies
echo   npm start          # Start server
echo   npm run dev        # Start with file watching
echo   docker build .     # Build Docker image
echo.

endlocal
pause
