# Developer scripts

## Local Kubernetes

- kind-up.ps1: creates the local kind cluster if needed, builds the sample workload image, loads it into kind, applies the local Kustomize overlay, and waits for two ready replicas.
- kind-down.ps1: deletes the local kind cluster.

Run from the repository root:

```powershell
.\scripts\kind-up.ps1
kubectl port-forward -n cloudforge svc/cloudforge-sample-app 3000:3000
```

See [Phase 9 notes](../docs/phase-9-notes.md).

## Container image

- build-image.ps1: builds the sample workload with immutable commit-SHA and short-SHA tags. It can optionally push to a registry when -Push and -Registry are supplied.
