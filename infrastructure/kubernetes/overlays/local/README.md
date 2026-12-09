# Local kind overlay

This overlay builds on the shared base manifests, uses the locally loaded image tag cloudforge-sample-app:local, and runs two replicas so the Service and readiness behaviour can be demonstrated on a laptop.

Apply it with:

```powershell
kubectl apply -k infrastructure/kubernetes/overlays/local
kubectl rollout status deployment/cloudforge-sample-app -n cloudforge
```

The scripts/kind-up.ps1 helper creates the cluster, builds and loads the image, applies this overlay, and waits for readiness.
