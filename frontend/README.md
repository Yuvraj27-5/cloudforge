# CloudForge dashboard

React 19 + TypeScript + Vite dashboard for the CloudForge deployment-risk platform.

## Run locally

Start the backend and PostgreSQL from the repository root first. Then:

```powershell
Copy-Item .env.example .env
npm ci
npm run dev
```

Open http://localhost:5173. The Vite development server proxies `/api` requests to the Spring Boot backend at http://localhost:8080.

## Dashboard areas

- **Projects:** create and browse tracked application repositories.
- **Deployments:** review deployment records and lifecycle status.
- **Deployment details:** inspect metrics, events, and risk assessments.
- **Risk:** review deployments that need a risk decision.

The UI uses TanStack Query for server state and a typed API client for backend requests. Business policy remains in the backend; the dashboard displays the API's decision rather than reimplementing it.

## Quality checks

```powershell
npm run lint
npm run build
```

## Maintainer

Maintained by [Yuvraj27-5](https://github.com/Yuvraj27-5).
