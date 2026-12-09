<#
.SYNOPSIS
    Deletes the local CloudForge kind cluster.
#>

[CmdletBinding()]
param(
    [string]$ClusterName = "cloudforge"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command kind -ErrorAction SilentlyContinue)) {
    throw "Required command 'kind' was not found."
}

kind delete cluster --name $ClusterName
if ($LASTEXITCODE -ne 0) {
    throw "Could not delete kind cluster '$ClusterName'."
}

Write-Host "Deleted kind cluster '$ClusterName'." -ForegroundColor Green
