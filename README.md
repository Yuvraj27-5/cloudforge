# CloudForge

[![CI](https://github.com/Yuvraj27-5/cloudforge/actions/workflows/ci.yml/badge.svg)](https://github.com/Yuvraj27-5/cloudforge/actions/workflows/ci.yml)

**Intelligent CI/CD and deployment-risk management for cloud-native applications.**

CloudForge adds a risk-aware decision gate between a successful build and a deployment. It collects delivery metrics, asks a machine-learning service to estimate deployment risk, and applies an explicit backend policy before a deployment can start.

The current milestone is a working local MVP: project and deployment management, deployment metrics, explainable risk assessment, a fail-closed decision gate, a sample workload, automated CI checks, and a local kind deployment. Prometheus/Grafana monitoring, automatic rollback, and live AWS/Azure provisioning remain planned milestones—not features to assume are already available.

## Product capabilities

- **Project management:** register repositories, target environments, and cloud-provider intent.
- **Deployment lifecycle:** record deployments and their state transitions.
- **Delivery metrics:** store test, coverage, complexity, vulnerability, and deployment-history signals.
- **Risk scoring:** a separate FastAPI service returns a risk score, risk band, and feature-level explanation.
- **Policy enforcement:** the Spring Boot backend owns the final decision. LOW can be approved, MEDIUM requires extra validation, and HIGH is blocked. Missing or unavailable risk assessments fail closed.
- **Sample workload:** a small Node.js service provides healthy and deliberately degraded modes for later deployment/rollback demonstrations.
- **Engineering quality:** frontend type-check/build, backend tests, sample-app tests, container smoke checks, and security scanning run in GitHub Actions.

> **Model limitation:** the initial risk model is trained on synthetic examples generated from documented assumptions. Its metrics measure how well it learns those assumptions; they are not evidence of real-world deployment-failure prediction. The API exposes `trained_on: "synthetic"` so this limitation remains visible.

## Architecture

```text
React + TypeScript (5173)
          |
          v
Spring Boot API (8080) ------ PostgreSQL 18
          |
          v
FastAPI risk service (8000)

Sample workload (Node.js / Docker, 3000)
```

| Component | Technology | Local address |
|---|---|---|
| Dashboard | React 19, TypeScript, Vite | http://localhost:5173 |
| API and policy engine | Java 25, Spring Boot 4.1 | http://localhost:8080 |
| API health | Spring Boot Actuator | http://localhost:8080/actuator/health |
| Risk service | Python, FastAPI, scikit-learn | http://localhost:8000 |
| Risk API documentation | FastAPI OpenAPI | http://localhost:8000/docs |
| Database | PostgreSQL 18 (Docker) | localhost:5433 |
| Sample workload | Node.js | http://localhost:3000 |

Only the backend communicates with PostgreSQL. The frontend calls the backend; the backend calls the stateless risk service.

## Quick start (Windows 11 + PowerShell)

### Prerequisites

- Git
- JDK 25
- Node.js 22.12+ or 24 LTS
- Python 3.13+
- Docker Desktop using the WSL2 backend

The repository includes the Maven wrapper; a separate Maven installation is not required.

### 1. Start PostgreSQL

From the repository root:

```powershell
Copy-Item .env.example .env
docker compose up -d
docker compose ps
```

The example configuration maps PostgreSQL to host port **5433**. The container listens on 5432 internally.

### 2. Start the backend

In a new terminal:

```powershell
cd backend
.\mvnw.cmd spring-boot:run
```

Verify: http://localhost:8080/actuator/health

### 3. Train and start the risk service

In a new terminal:

```powershell
cd ml-service
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements-dev.txt
python -m app.models.train
uvicorn app.main:app --reload --port 8000
```

Training creates a local `risk_model.joblib` file. It is intentionally not committed; train it after cloning. Verify the model is loaded at http://localhost:8000/health and open the API docs at http://localhost:8000/docs.

If PowerShell blocks virtual-environment activation, run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once, then activate again.

### 4. Start the dashboard

In a new terminal:

```powershell
cd frontend
Copy-Item .env.example .env
npm ci
npm run dev
```

Open http://localhost:5173.

### 5. Optional: run the sample workload

From the repository root:

```powershell
docker compose --profile sample up -d --build
```

Open http://localhost:3000/health.

## Verify the system

| Check | Expected result |
|---|---|
| `GET /actuator/health` | Backend and database report UP |
| `GET /api/v1/system/info` | Service metadata reports milestone 8 |
| `GET /api/v1/projects` | Paginated project collection |
| `GET /health` on port 8000 | Risk service UP and model_loaded true after training |
| `POST /predict-risk` | Risk score, band, recommendation, and explanation |
| Dashboard | Projects, deployments, and risk pages load from the API |

For the guided walkthrough, see [docs/INTERVIEW-DEMO.md](docs/INTERVIEW-DEMO.md).

## Optional: deploy the sample workload to local Kubernetes

Install Docker Desktop, kind, and kubectl. Start Docker Desktop, then run:

```powershell
.\scripts\kind-up.ps1
```

In another terminal, expose the ClusterIP service:

```powershell
kubectl port-forward -n cloudforge svc/cloudforge-sample-app 3000:3000
```

Open http://localhost:3000/health. Inspect pods and services with `kubectl get pods,services -n cloudforge`. See [docs/phase-9-notes.md](docs/phase-9-notes.md) for the design and teardown instructions.

## Tests and quality checks

Run each suite from its module directory:

```powershell
# Backend
cd backend
.\mvnw.cmd test

# ML service
cd ..\ml-service
pytest

# Frontend
cd ..\frontend
npm run lint
npm run build

# Sample workload
cd ..\sample-app
npm test
```

GitHub Actions runs the automated checks on pull requests to `main` and pushes to `main`. A green CI run is the verification signal; do not describe a feature as tested unless its relevant check has passed.

## Repository map

```text
backend/          Spring Boot API, persistence, policy engine, tests
frontend/         React dashboard and typed API client
ml-service/       FastAPI scoring service, training pipeline, tests
sample-app/       Controlled workload for deployment experiments
infrastructure/   Planned local Kubernetes, AWS, and Azure manifests
monitoring/       Planned Prometheus and Grafana configuration
docs/             Architecture, roadmap, environment, and demo guide
.github/workflows/ CI and security automation
```

## Roadmap

| Milestone | Status |
|---|---|
| 0–9: local platform, CRUD, deployment lifecycle, sample workload, CI, Docker, security checks, ML risk scoring, policy gate, local kind deployment | Implemented in the repository |
| 9: local Kubernetes deployment with verified probes | Implemented; CI smoke-tested |
| 10: Prometheus metrics and Grafana dashboards | Planned |
| 11: health-based automatic rollback | Planned |
| 12: AWS ECR/EKS provider | Planned |
| 13: Azure ACR/AKS provider | Planned |

Track the exit criteria in [docs/roadmap.md](docs/roadmap.md). Cloud credentials and paid infrastructure are not required for the local MVP.

## Security and configuration

- Copy `.env.example` to `.env`; never commit real secrets.
- The committed environment file contains local-development placeholders only.
- Use GitHub Actions secrets, AWS IAM roles, or Azure managed identity for real credentials.
- Do not use synthetic-model scores as a production deployment-safety guarantee.
- Review dependency and container scan findings before deploying outside a local environment.

## Maintainer

Maintained by **Yuvraj** — [GitHub: Yuvraj27-5](https://github.com/Yuvraj27-5).

Copyright © 2026 Yuvraj27-5. Third-party dependencies and any future externally sourced components remain subject to their respective licenses and notices.
