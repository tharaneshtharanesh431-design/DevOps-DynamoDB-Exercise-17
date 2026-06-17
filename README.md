# EKS IRSA & DynamoDB Integration (Exercise 17)

This repository implements a production-ready AWS EKS IRSA (IAM Roles for Service Accounts) solution where a Kubernetes application can access DynamoDB **WITHOUT** using static AWS Access Keys or Secret Keys. Instead, the application assumes a least-privilege IAM Role using temporary credentials generated via OIDC identity federation.

## Repository Structure

```
├── app/
│   ├── app.py             # Python application using boto3 to read/write DynamoDB
│   ├── requirements.txt   # Python dependencies (boto3)
│   └── Dockerfile         # Multi-stage image containerizing the application
├── k8s-app/
│   ├── namespace.yaml     # Dedicated Kubernetes namespace ('irsa-demo')
│   ├── service-account.yaml # ServiceAccount annotated with the IRSA IAM Role ARN
│   ├── deployment.yaml    # Production-ready Deployment manifest using ECR image
│   └── irsa-test-pod.yaml # ConfigMap-mounted runner for testing/verifying instantly
└── terraform/
    ├── provider.tf        # AWS provider settings
    ├── versions.tf        # Pinning Terraform & Provider versions
    ├── variables.tf       # Parameterizing infrastructure specs
    ├── terraform.tfvars   # Dev-specific configuration parameters
    ├── vpc.tf             # Networking stack (VPC, subnets, IGW, NAT GW, routes)
    ├── eks.tf             # EKS Control Plane, worker node group, and OIDC config
    ├── dynamodb.tf        # DynamoDB demo table
    ├── iam-policy.tf      # Least-privilege IAM policy for DynamoDB
    ├── irsa-role.tf       # OIDC-linked IAM trust relationship role
    └── outputs.tf         # Resource endpoints & ARN outputs
```

---

## Architecture Overview

```mermaid
graph TD
    Pod[EKS Pod: irsa-demo-app] -->|Uses| SA[Service Account: irsa-demo-sa]
    SA -->|Annotated with| IAMRole[IAM Role: eks-irsa-demo-irsa-dynamodb-role]
    Pod -->|STS AssumeRoleWithWebIdentity| STS[AWS STS Service]
    STS -->|Validates Token against| OIDC[EKS OIDC Identity Provider]
    STS -->|Returns| TempCredentials[Temporary AWS Credentials]
    Pod -->|Reads/Writes using TempCredentials| DynamoDB[DynamoDB: eks-irsa-demo-table]
```

---

## 🚀 Execution & Deployment Guide

### 1. Terraform Infrastructure Provisioning
Navigate to the `terraform` directory to initialize and deploy the AWS infrastructure:
```bash
cd terraform
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply "tfplan"
```
*Note: Provisioning the VPC, EKS cluster, managed node groups, and addons takes approximately 12–15 minutes.*

### 2. Configure Local Kubectl Connection
Update your local `kubeconfig` to point to the newly created EKS cluster:
```bash
aws eks update-kubeconfig --name eks-irsa-demo --region ap-southeast-2
```

### 3. Deploy Kubernetes Manifests
Deploy the namespace, annotated ServiceAccount, and application manifests:
```bash
cd ..
kubectl apply -f k8s-app/namespace.yaml
kubectl apply -f k8s-app/service-account.yaml
kubectl apply -f k8s-app/irsa-test-pod.yaml
```

---

## 🔍 Verification & Diagnostics

To verify that the pod has successfully assumed the IAM role and can perform DynamoDB operations, execute the following commands:

### Verify Pod Environment Variables (EKS Webhook Injection)
Check that EKS has successfully injected the web identity token path and the role ARN:
```bash
kubectl exec -n irsa-demo deployment/irsa-demo-app -- env | grep -E "AWS_ROLE_ARN|AWS_WEB_IDENTITY_TOKEN_FILE"
```
**Expected Output:**
```env
AWS_ROLE_ARN=arn:aws:iam::344626518012:role/eks-irsa-demo-irsa-dynamodb-role
AWS_WEB_IDENTITY_TOKEN_FILE=/var/run/secrets/eks.amazonaws.com/serviceaccount/token
```

### Verify Application Logs (Successful DynamoDB Operations)
Examine the logs of the running pod to verify that PutItem, GetItem, and UpdateItem execute successfully without static credentials:
```bash
kubectl logs -n irsa-demo deployment/irsa-demo-app
```
**Expected Output:**
```
Initializing DynamoDB client for region: ap-southeast-2...
Targeting table: eks-irsa-demo-table
Generated test item ID: d95f87b8-2ea9-42b7-bd20-0081d451a9ad

--- 1. Performing PutItem ---
PutItem succeeded! Response Status Code: 200

--- 2. Performing GetItem ---
GetItem succeeded! Retrieved item: {'payload': 'Hello from EKS IRSA Pod!', 'id': 'd95f87b8-2ea9-42b7-bd20-0081d451a9ad', 'timestamp': Decimal('1776507186'), 'status': 'inserted'}

--- 3. Performing UpdateItem ---
UpdateItem succeeded! Updated attributes: {'status': 'updated', 'updated_timestamp': Decimal('1776507187')}

--- 4. Verifying update with GetItem ---
Final GetItem retrieved: {'payload': 'Hello from EKS IRSA Pod!', 'id': 'd95f87b8-2ea9-42b7-bd20-0081d451a9ad', 'timestamp': Decimal('1776507186'), 'status': 'updated', 'updated_timestamp': Decimal('1776507187')}

--- All DynamoDB operations completed successfully! ---
```

---

## 🧹 Cleanup
To tear down the created EKS resources, DynamoDB table, and VPC network, run the following:
```bash
# Delete Kubernetes resources
kubectl delete -f k8s-app/irsa-test-pod.yaml
kubectl delete -f k8s-app/service-account.yaml
kubectl delete -f k8s-app/namespace.yaml

# Destroy AWS resources
cd terraform
terraform destroy -auto-approve
```
