# Lesson 7 — Recreate the Stack (AWS + Terraform + EKS + Helm + Django)

## This README demostrates rebuilding the entire environment from scratch:

• Remote Terraform state (S3 + DynamoDB)
• Networking (VPC with 3 public + 3 private subnets, IGW, NAT)
• ECR repository (push Django image)
• EKS cluster (managed node group)
• metrics-server (for HPA)
• Helm deploy of the app (Service LoadBalancer, HPA, ConfigMap)

### Prerequisites

    •	AWS account + credentials configured locally (aws configure or profile)
    •	Terraform ≥ 1.5, kubectl, Helm ≥ 3.11, Docker (with Buildx)
    •	Repo structure already scaffolded as:

````
lesson-7/
├─ main.tf
├─ backend.tf
├─ outputs.tf
├─ modules/
│  ├─ s3-backend/ (s3.tf, dynamodb.tf, variables.tf, outputs.tf)
│  ├─ vpc/        (vpc.tf, routes.tf, variables.tf, outputs.tf)
│  ├─ ecr/        (ecr.tf, variables.tf, outputs.tf)
│  └─ eks/        (eks.tf, variables.tf, outputs.tf)
└─ charts/
   └─ django-app/
      ├─ Chart.yaml
      ├─ values.yaml
      └─ templates/
         ├─ _helpers.tpl
         ├─ configmap.yaml
         ├─ deployment.yaml
         ├─ hpa.yaml
         └─ service.yaml
         ```
````

## Environment Variables (optional, recommended)

```
# Use your AWS profile/region or omit AWS_PROFILE if not needed
export AWS_PROFILE="goit"
export REGION="us-east-1"

# Fill with YOUR unique bucket name from the s3-backend module
export TF_BUCKET="lesson-7-tfstate-yourunique-12345"
export TF_DDB="terraform-locks-lesson7"
```

## Create Remote State Backend (S3 + DynamoDB)

```
terraform {
  backend "s3" {
    bucket         = "lesson-7-tfstate-yourunique-12345"
    key            = "lesson-7/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks-lesson7"
    encrypt        = true
  }
}
```

### Initialize & create only the backend resources:

```
cd lesson-7
terraform init
terraform apply -auto-approve -target=module.s3_backend
terraform init -reconfigure
terraform plan

```

## Create VPC (Networking)

```
terraform apply -auto-approve -target=module.vpc
terraform output vpc_id
terraform output public_subnet_ids
terraform output private_subnet_ids
```

## Create ECR and Push the App Image

```
terraform apply -auto-approve -target=module.ecr
ECR_URI=$(terraform output -raw ecr_repository)
echo "$ECR_URI"
```

### Build & push your Django image (for linux/amd64 nodes)

```
# Create/enable a builder (no-op if it exists)
docker buildx create --use >/dev/null 2>&1 || true

# Build for amd64 and push tag v1 to ECR
docker buildx build \
  --platform linux/amd64 \
  -t "${ECR_URI}:v1" \
  . \
  --push
```

## Create the EKS Cluster

```
terraform apply -auto-approve -target=module.eks
aws eks update-kubeconfig --region "$REGION" --name "$(terraform output -raw eks_cluster_name)"
kubectl get nodes
```

## Install metrics-server (for HPA)

```
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server
helm repo update
helm upgrade --install metrics-server metrics-server/metrics-server -n kube-system \
  --set "args={--kubelet-insecure-tls,--kubelet-preferred-address-types=InternalIP}" \
  --wait
kubectl get deployment metrics-server -n kube-system
```

## Configure Helm Chart and Deploy

Deploy:

```
kubectl create namespace web || true
helm lint charts/django-app
helm upgrade --install django charts/django-app -n web --wait --atomic --timeout 10m
```

Verify:

```
kubectl get pods -n web
kubectl get svc -n web
kubectl get hpa -n web

# Get external address and test
EXTERNAL=$(kubectl get svc django-django-app -n web -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "http://${EXTERNAL}/"
curl -I "http://${EXTERNAL}/" || true
```

![alt text](image.png)
![alt text](image-1.png)
![alt text](image-2.png)
