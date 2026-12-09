<#
.SYNOPSIS
    Builds CloudForge's sample workload and deploys it to a local kind cluster.

.DESCRIPTION
    Requires Docker Desktop, kind, kubectl, and a working Docker daemon.
    Creates the kind cluster if it does not exist, builds and loads the local
    image, applies the Kustomize overlay, and waits for both replicas to be ready.
#>

[CmdletBinding()]
param(
    [string]$ClusterName = "cloudforge"
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

foreach ($command in @("docker", "kind", "kubectl")) {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) {
        throw "Required command '$command' was not found. Install Docker Desktop, kind, and kubectl first."
    }
}

docker info | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Docker is not running. Start Docker Desktop and retry."
}

$clusters = @(kind get clusters)
if ($LASTEXITCODE -ne 0) {
    throw "Could not query kind clusters."
}

if ($clusters -notcontains $ClusterName) {
    Write-Host "Creating kind cluster '$ClusterName'..." -ForegroundColor Cyan
    kind create cluster --name $ClusterName --wait 120s
    if ($LASTEXITCODE -ne 0) { throw "kind cluster creation failed." }
}

kubectl config use-context "kind-$ClusterName"
if ($LASTEXITCODE -ne 0) { throw "Could not select kind context." }

$commitSha = (git rev-parse --short HEAD).Trim()
if ($LASTEXITCODE -ne 0) { throw "Could not read the current Git commit." }
$buildTime = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
$image = "cloudforge-sample-app:local"

Write-Host "Building $image from commit $commitSha..." -ForegroundColor Cyan
docker build --build-arg "COMMIT_SHA=$commitSha" --build-arg "APP_VERSION=$commitSha" --build-arg "BUILD_TIME=$buildTime" --tag $image ./sample-app
if ($LASTEXITCODE -ne 0) { throw "Sample-app image build failed." }

Write-Host "Loading image into kind..." -ForegroundColor Cyan
kind load docker-image $image --name $ClusterName
if ($LASTEXITCODE -ne 0) { throw "Could not load the image into kind." }

Write-Host "Applying Kubernetes manifests..." -ForegroundColor Cyan
kubectl apply -k infrastructure/kubernetes/overlays/local
if ($LASTEXITCODE -ne 0) { throw "Kubernetes manifest application failed." }

Write-Host "Waiting for the deployment..." -ForegroundColor Cyan
kubectl rollout status deployment/cloudforge-sample-app -n cloudforge --timeout=120s
if ($LASTEXITCODE -ne 0) { throw "The sample-app deployment did not become ready." }

kubectl get pods,services -n cloudforge -o wide
if ($LASTEXITCODE -ne 0) { throw "Could not inspect the deployed workload." }

Write-Host ""
Write-Host "CloudForge sample workload is ready in kind." -ForegroundColor Green
Write-Host "In a separate terminal, run:"
Write-Host "  kubectl port-forward -n cloudforge svc/cloudforge-sample-app 3000:3000"
Write-Host "Then open http://localhost:3000/ and http://localhost:3000/health"
