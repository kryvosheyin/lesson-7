terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.30"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.13"
    }
  }
}

provider "aws" {
  region  = "us-east-1"   # change if needed
  # profile = "YOUR_PROFILE"  # uncomment/set if you use profiles
}


module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = "lesson-7-tfstate-kryvosheyin-787878"   
  table_name  = "terraform-locks-lesson7"
  region      = "us-east-1"
  tags = { Project = "lesson-7", Module = "s3-backend" }
}


module "vpc" {
  source             = "./modules/vpc"
  vpc_cidr_block     = "10.1.0.0/16"
  public_subnets     = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]
  private_subnets    = ["10.1.4.0/24", "10.1.5.0/24", "10.1.6.0/24"]
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
  vpc_name           = "lesson-7-vpc"
  tags = { Project = "lesson-7", Module = "vpc" }
}


module "ecr" {
  source       = "./modules/ecr"
  ecr_name     = "lesson-7-django-ecr"
  scan_on_push = true
  tags = { Project = "lesson-7", Module = "ecr" }
}


module "eks" {
  source = "./modules/eks"

  cluster_name        = "lesson-7-eks"
  kubernetes_version  = "1.29"
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  public_subnet_ids   = module.vpc.public_subnet_ids

  desired_size   = 2
  min_size       = 2
  max_size       = 6
  instance_types = ["t3.medium"]

  tags = { Project = "lesson-7", Module = "eks" }
}

module "jenkins" {
  source        = "./modules/jenkins"
  namespace     = "jenkins"
  release_name  = "jenkins"
  chart_version = "4.10.2"
  service_type  = "LoadBalancer"

  admin_user     = "admin"
  admin_password = "admin1234!" # change later
}

# Get live cluster connection details from your EKS module
data "aws_eks_cluster" "this" {
  name = module.eks.cluster_name
}

data "aws_eks_cluster_auth" "this" {
  name = module.eks.cluster_name
}

# Kubernetes provider -> EKS
provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.this.token
}

# Helm provider -> use the same Kubernetes connection
provider "helm" {
  kubernetes = {
    host                   = data.aws_eks_cluster.this.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.this.token
  }
}

module "argo_cd" {
  source          = "./modules/argo_cd"

  namespace       = "argocd"
  release_name    = "argo-cd"
  chart_version   = "5.51.6"
  service_type    = "LoadBalancer"

  app_name        = "django-app"
  app_project     = "default"
  app_namespace   = "web"

  repo_url        = "https://github.com/kryvosheyin/lesson-7.git"
  repo_path       = "charts/django-app"
  target_revision = "main"
}