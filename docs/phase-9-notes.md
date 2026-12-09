# Phase 9 — Local Kubernetes deployment

Phase 9 deploys the existing sample workload to a real local Kubernetes cluster before introducing cloud credentials or provider-specific infrastructure.

## What is included

- Kustomize base manifests for a namespace, ConfigMap, Deployment, and ClusterIP Service.
- A local overlay that selects the cloudforge-sample-app:local image and runs two replicas.
- A Windows PowerShell bootstrap script that creates a kind cluster when needed, builds the sample image, loads it into kind, applies the manifests, and waits for rollout.
- A teardown script for the local kind cluster.
- A GitHub Actions smoke test that builds the image, starts kind, deploys the manifests, checks both replicas, and calls the workload through a port-forward.

## Reliability and security choices

- Readiness checks use /ready; liveness checks use /health. A pod that is not ready is removed from service endpoints without being restarted.
- A startup probe gives the Node.js process time to start before liveness checks begin.
- The Deployment uses a rolling update with maxUnavailable: 0.
- The image is loaded into kind and uses imagePullPolicy: IfNotPresent; no external registry is required.
- The pod runs as UID/GID 1000, has a read-only root filesystem, drops Linux capabilities, disables privilege escalation, uses the RuntimeDefault seccomp profile, and does not mount a service-account token.
- CPU and memory requests/limits are set to keep the local workload bounded.
- The sample app supports controlled failure modes, but automatic rollback is not part of Phase 9.

## Run on Windows 11

Install Docker Desktop, kind, and kubectl. Start Docker Desktop, then run from the repository root:

```powershell
.\scripts\kind-up.ps1
```

In another terminal, expose the ClusterIP service:

```powershell
kubectl port-forward -n cloudforge svc/cloudforge-sample-app 3000:3000
```

Open http://localhost:3000/, /health, and /ready.

Inspect the workload:

```powershell
kubectl get pods,services -n cloudforge -o wide
kubectl describe deployment cloudforge-sample-app -n cloudforge
kubectl get endpoints cloudforge-sample-app -n cloudforge
```

Delete the local cluster when finished:

```powershell
.\scripts\kind-down.ps1
```

## Exit criteria

- [x] Sample workload builds as a local Docker image.
- [x] Image loads into kind without a registry.
- [x] Two replicas become Ready.
- [x] Service routes traffic to ready pods.
- [x] Startup, readiness, and liveness probes are configured independently.
- [x] GitHub Actions verifies rollout and the HTTP health endpoint.

## Boundary of this milestone

The manifests and scripts prove the sample workload can run in local Kubernetes. The Spring Boot API does not yet create Kubernetes Deployments dynamically; that orchestration adapter, Prometheus/Grafana, automatic rollback, and cloud-provider integrations remain separate roadmap work.
