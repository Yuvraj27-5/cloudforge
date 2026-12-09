# CloudForge interview demo runbook

This guide is a repeatable local walkthrough of the features implemented in the current MVP. It deliberately separates implemented behaviour from planned Kubernetes/cloud milestones.

## Before the interview

### Requirements

- JDK 25
- Node.js 22.12+ or 24 LTS
- Python 3.13+
- Docker Desktop (WSL2 backend)
- Git

### Start the services

From the repository root, start PostgreSQL:

```powershell
Copy-Item .env.example .env
docker compose up -d
```

Terminal 1 — backend:

```powershell
cd backend
.\mvnw.cmd spring-boot:run
```

Terminal 2 — train and start the ML service:

```powershell
cd ml-service
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt
python -m app.models.train
uvicorn app.main:app --reload --port 8000
```

Terminal 3 — dashboard:

```powershell
cd frontend
Copy-Item .env.example .env
npm ci
npm run dev
```

Open http://localhost:5173. Confirm backend health at http://localhost:8080/actuator/health and model health at http://localhost:8000/health.

## Five-minute walkthrough

1. **Projects:** create a project using a repository URL, default branch, target provider, and environment. Explain that project metadata is persisted by the Spring Boot API in PostgreSQL.
2. **Deployment lifecycle:** open the project and create a deployment record with a commit SHA and trigger metadata. Show the deployment record and its lifecycle events.
3. **Metrics:** record the deployment's test pass rate, coverage, code complexity, vulnerability counts, and other required metrics. Explain that the risk service validates a fixed feature schema rather than accepting arbitrary input.
4. **Risk assessment:** request an assessment from the deployment detail view. Show the score, risk band, recommendation, and top contributing factors.
5. **Policy gate:** explain that the ML service recommends a risk level, but the backend owns the final policy. A deployment without an assessment or with a blocking decision cannot transition to RUNNING.
6. **Failure behaviour:** show the API health endpoints. Explain that an unavailable model returns 503 and the backend fails closed rather than silently approving a deployment.

## Technical explanation

- **Why separate the ML service?** The scorer is stateless and independently testable. The backend owns project/deployment state, persistence, and policy.
- **Why keep thresholds in the backend?** Policy can change without retraining the estimator; the model produces a probability, not an authorization.
- **Why fail closed?** Missing metrics or an unavailable risk provider must not be interpreted as a safe score.
- **How are explanations produced?** The current implementation uses feature occlusion against the training-set median. Contributions are local comparisons and are not guaranteed to sum to the final score.
- **What is the model trained on?** Synthetic data generated from explicit assumptions. Do not present its ROC AUC or accuracy as validated real-world performance.
- **What is not implemented yet?** Local Kubernetes deployment, Prometheus/Grafana monitoring, automatic rollback, and live AWS/Azure provisioning are later roadmap milestones.

## Pre-demo checklist

- [ ] PostgreSQL container is healthy.
- [ ] Backend health reports UP and the database component is UP.
- [ ] ML health reports `model_loaded: true`.
- [ ] Dashboard loads without API errors.
- [ ] A sample project exists or can be created.
- [ ] A deployment has complete metrics before requesting risk assessment.
- [ ] The risk result shows `trained_on: synthetic`.
- [ ] No secrets or personal environment files are committed.

## Resume wording (use only after personally verifying the demo)

**CloudForge — Risk-Aware CI/CD and Deployment Management Platform**

Built a multi-service platform with a React/TypeScript dashboard, Spring Boot API, PostgreSQL persistence, and a FastAPI/scikit-learn risk service. Implemented deployment lifecycle management, explainable risk scoring, and a fail-closed policy gate; automated build, test, container, and security checks with GitHub Actions.

Before claiming a performance improvement, cloud deployment, Kubernetes orchestration, or automatic rollback, implement it and retain evidence from a successful test run.
