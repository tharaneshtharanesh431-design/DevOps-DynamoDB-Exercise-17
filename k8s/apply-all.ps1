# ─────────────────────────────────────────────────────────────────
# Post-Provisioning Script
# Run AFTER: terragrunt apply in live/dev/eks
# Purpose  : Configure kubectl, install Metrics Server,
#            install Cluster Autoscaler with correct role ARN
# ─────────────────────────────────────────────────────────────────

param(
  [string]$ClusterName = "eks-dev",
  [string]$Region      = "ap-southeast-2"
)

$root = Split-Path $PSScriptRoot -Parent

Write-Host ""
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " EKS Post-Provisioning Script" -ForegroundColor Cyan
Write-Host " Cluster : $ClusterName" -ForegroundColor Cyan
Write-Host " Region  : $Region" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Cyan

# ── Step 1: Update kubeconfig ─────────────────────────────────────
Write-Host ""
Write-Host "[1/5] Updating kubeconfig..." -ForegroundColor Yellow
aws eks update-kubeconfig --name $ClusterName --region $Region
if ($LASTEXITCODE -ne 0) { Write-Error "Failed to update kubeconfig"; exit 1 }
Write-Host "      ✅ kubeconfig updated" -ForegroundColor Green

# ── Step 2: Verify cluster connectivity ───────────────────────────
Write-Host ""
Write-Host "[2/5] Verifying cluster connectivity..." -ForegroundColor Yellow
kubectl cluster-info
if ($LASTEXITCODE -ne 0) { Write-Error "Cannot connect to cluster"; exit 1 }
Write-Host "      ✅ Cluster reachable" -ForegroundColor Green

# ── Step 3: Apply Namespaces ──────────────────────────────────────
Write-Host ""
Write-Host "[3/5] Creating namespaces (dev, prod)..." -ForegroundColor Yellow
kubectl apply -f "$root\k8s\namespaces.yaml"
if ($LASTEXITCODE -ne 0) { Write-Error "Failed to create namespaces"; exit 1 }
Write-Host "      ✅ Namespaces created" -ForegroundColor Green

# ── Step 4: Install Metrics Server ───────────────────────────────
Write-Host ""
Write-Host "[4/5] Installing Metrics Server..." -ForegroundColor Yellow
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
if ($LASTEXITCODE -ne 0) { Write-Error "Failed to install Metrics Server"; exit 1 }

Write-Host "      Waiting 60s for Metrics Server to be ready..."
Start-Sleep -Seconds 60
kubectl rollout status deployment/metrics-server -n kube-system --timeout=120s
Write-Host "      ✅ Metrics Server ready" -ForegroundColor Green

# ── Step 5: Install Cluster Autoscaler ───────────────────────────
Write-Host ""
Write-Host "[5/5] Installing Cluster Autoscaler..." -ForegroundColor Yellow

# Get role ARN from terragrunt output
Write-Host "      Fetching Cluster Autoscaler IAM role ARN from Terraform output..."
Push-Location "$root\live\dev\eks"
$roleArn = terragrunt output -raw cluster_autoscaler_role_arn 2>$null
Pop-Location

if (-not $roleArn -or $roleArn -eq "") {
    Write-Error "Could not retrieve cluster_autoscaler_role_arn from terragrunt output."
    Write-Host "  Run manually: cd live\dev\eks && terragrunt output cluster_autoscaler_role_arn"
    exit 1
}
Write-Host "      Role ARN: $roleArn"

# Substitute placeholders in the YAML template
$caYaml = Get-Content "$root\k8s\cluster-autoscaler.yaml" -Raw
$caYaml = $caYaml -replace "PLACEHOLDER_ROLE_ARN", $roleArn
$caYaml = $caYaml -replace "PLACEHOLDER_CLUSTER_NAME", $ClusterName

# Write substituted YAML to a temp file
$tmpYaml = "$root\k8s\cluster-autoscaler-rendered.yaml"
[System.IO.File]::WriteAllText($tmpYaml, $caYaml, [System.Text.UTF8Encoding]::new($false))

# Apply the rendered manifest
kubectl apply -f $tmpYaml
if ($LASTEXITCODE -ne 0) { Write-Error "Failed to install Cluster Autoscaler"; exit 1 }

Write-Host "      Waiting 30s for Cluster Autoscaler to start..."
Start-Sleep -Seconds 30
kubectl rollout status deployment/cluster-autoscaler -n kube-system --timeout=120s
Write-Host "      ✅ Cluster Autoscaler ready" -ForegroundColor Green

# ── Final Validation ──────────────────────────────────────────────
Write-Host ""
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host " VALIDATION RESULTS" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Cyan

Write-Host ""
Write-Host "▶  kubectl get nodes" -ForegroundColor Yellow
kubectl get nodes -o wide

Write-Host ""
Write-Host "▶  kubectl get ns" -ForegroundColor Yellow
kubectl get ns

Write-Host ""
Write-Host "▶  kubectl top nodes (requires ~2 min warmup)" -ForegroundColor Yellow
kubectl top nodes

Write-Host ""
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Green
Write-Host " ✅ EKS Platform fully operational!" -ForegroundColor Green
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Green