# Kubernetes deployment

Phase 9 deploys the CloudForge sample workload to a local kind cluster.

## Layout

- base/: namespace, ConfigMap, Deployment, and ClusterIP Service.
- overlays/local/: local image tag and two replicas for a repeatable laptop demo.

## Run

From the repository root on Windows 11, with Docker Desktop, kind, and kubectl installed:

```powershell
.\scripts\kind-up.ps1
```

Then, in another terminal:

```powershell
kubectl port-forward -n cloudforge svc/cloudforge-sample-app 3000:3000
```

Open http://localhost:3000/health. Inspect the deployment with `kubectl get pods,services -n cloudforge`.

Tear down the local cluster with `.scripts\kind-down.ps1`.

See [Phase 9 notes](../../docs/phase-9-notes.md) for probe, security-context, and CI details. The current milestone deploys the sample workload; dynamic Kubernetes orchestration from the Spring Boot API is not implemented yet.
