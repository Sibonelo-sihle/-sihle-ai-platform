# Sihle AI Platform

Personal AI OS web platform with a command center, trading dashboard, and backend API.

## Local development

1. Install dependencies:
```bash
npm install
```
2. Create a local environment file:
```bash
copy .env.example .env
```
3. Edit `.env` and set your `GEMINI_API_KEY`. To use the real API, set:
```env
AI_USE_MOCK=false
```
4. Start the server:
```bash
npm run dev
```
5. Open the app:
- `http://localhost:3000`
- `http://localhost:3000/dashboard`

## Docker

Build locally:
```bash
docker build -t sihle-ai-platform .
```
Run the container:
```bash
docker run -p 3000:3000 --env-file .env sihle-ai-platform
```

## Docker Compose

Run the app with Docker Compose:
```bash
docker compose up --build
```

This will:
- build the app image from `Dockerfile`
- expose port `3000`
- mount `uploads` and `sihle_memory.db` for persistent storage
- load environment variables from `.env`

## GitHub CI / Docker Hub / GHCR

A GitHub Actions workflow is configured at `.github/workflows/ci.yml`.

To publish a Docker image to Docker Hub, set these repository secrets:
- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `DOCKERHUB_REPOSITORY` (e.g. `yourname/sihle-ai-platform`)

If you cannot create a Docker Hub repo, the workflow will also push to GitHub Container Registry automatically using `GITHUB_TOKEN`.

Then push to `main` or `master`.

## Notes

- Do not commit `.env`; it is ignored by `.gitignore`.
- The app will use local mock AI replies if `AI_USE_MOCK=true`.
