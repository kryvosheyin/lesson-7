# Step-by-step instructions for completing the final project

## Task description

Technical requirements:

1. Infrastructure: AWS using Terraform
2. Components: VPC, EKS, RDS, ECR, Jenkins, Argo CD, Prometheus, Grafana

---

## Project structure

```
Project/
│
├── main.tf         # Main file for connecting modules
├── backend.tf        # Setting up the backend for states (S3 + DynamoDB)
├── outputs.tf        # ЗGeneral resource conclusions
│
├── modules/         # Catalog with all modules
│  ├── s3-backend/     # Module for S3 and DynamoDB
│  │  ├── s3.tf      # Creating an S3 bucket
│  │  ├── dynamodb.tf   # Creating DynamoDB
│  │  ├── variables.tf   # Variables for S3
│  │  └── outputs.tf    # Displaying information about S3 and DynamoDB
│  │
│  ├── vpc/         # Module for VPC
│  │  ├── vpc.tf      # Creating VPC, subnets, Internet Gateway
│  │  ├── routes.tf    # Routing settings
│  │  ├── variables.tf   # Variables for VPC
│  │  └── outputs.tf  
│  ├── ecr/         # Module for ECR
│  │  ├── ecr.tf      # Creating an ECR repository
│  │  ├── variables.tf   # Variables for ECR
│  │  └── outputs.tf    # Output repository URL
│  │
│  ├── eks/           # Kubernetes cluster module
│  │  ├── eks.tf        # Creating a cluster
│  │  ├── aws_ebs_csi_driver.tf # Installing the csi drive plugin
│  │  ├── variables.tf   # Variables for EKS
│  │  └── outputs.tf    # Displaying cluster information
│  │
│  ├── rds/         # Module for RDS
│  │  ├── rds.tf      # Creating an RDS database 
│  │  ├── aurora.tf    # Creating an aurora database cluster  
│  │  ├── shared.tf    # Shared resources 
│  │  ├── variables.tf   # Variables (resources, credentials, values)
│  │  └── outputs.tf  
│  │ 
│  ├── jenkins/       # Jenkins Helm installation module
│  │  ├── jenkins.tf    # Helm release for Jenkins
│  │  ├── variables.tf   # Variables (resources, credentials, values)
│  │  ├── providers.tf   # Provider declarations
│  │  ├── values.yaml   # Jenkins configuration
│  │  └── outputs.tf    # Outputs (URL, admin password)
│  │ 
│  └── argo_cd/       # New module for Helm installation Argo CD
│    ├── jenkins.tf    # Helm release for Jenkins
│    ├── variables.tf   # Variables (chart version, namespace, repo URL, etc.)
│    ├── providers.tf   # Kubernetes+Helm. ported from the jenkins module
│    ├── values.yaml   # Custom Argo CD configuration
│    ├── outputs.tf    # Outputs (hostname, initial admin password)
│		  └──charts/         # Helm chart for creating apps
│ 	 	  ├── Chart.yaml
│	 	  ├── values.yaml     # List of applications, repositories
│			  └── templates/
│		    ├── application.yaml
│		    └── repository.yaml
├── charts/
│  └── django-app/
│    ├── templates/
│    │  ├── deployment.yaml
│    │  ├── service.yaml
│    │  ├── configmap.yaml
│    │  └── hpa.yaml
│    ├── Chart.yaml
│    └── values.yaml   # ConfigMap with environment variables
└──Django
			 ├── app\
			 ├── Dockerfile
			 ├── Jenkinsfile
			 └── docker-compose.yaml

```

# Execution Steps

## Environment Preparation:

Initialize Terraform. Verify all required variables and parameters.

    github_pat  = <github token>
    github_user  = <github username>
    github_repo_url = "https://github.com/<repo>.git"
    github_branch = "main"

    rds_password = <rds_password>
    rds_username = <rds_username>
    rds_database_name = <rds_database_name>
    rds_publicly_accessible = true

    # true → creates Aurora Cluster + writer
    # false → creates one aws_db_instance
    rds_use_aurora = true
    rds_multi_az = false
    rds_backup_retention_period = "0"

## Infrastructure deployment:

region за замовченням us-east-1

```bash

terraform init
terraform plan
terraform apply

```

## kubectl configuration

```bash

aws eks update-kubeconfig --region us-east-1 --name <your_cluster_name>

kubectl get nodes

kubectl get svc -A

```

Open Jenkins LoadBalancer URL (username: admin; password: admin123)

run the seed-job task (this will create a new django-docker task) run the django-docker task: Build and upload the
Docker image to ECR Merge the MR in your repository with the application version update (according to the build number
of the Jenkins django-docker task)

## Availability check:

Jenkins:

```bash

kubectl port-forward svc/jenkins 8080:8080 -n jenkins

```

Argo CD:

```bash

kubectl port-forward svc/argocd-server 8081:443 -n argocd

```

## Monitoring and checking metrics:

Grafana:

```bash

kubectl port-forward svc/grafana 3000:80 -n monitoring

```

open http://localhost:3000 enter the username admin and password using the following command kubectl get secret
--namespace monitoring kube-prometheus-stack-grafana -o jsonpath="{.data.admin-password}" | base64 --decode Check the
status of metrics in Grafana Dashboard.

## Removing resources

```bash

terraform destroy

```
