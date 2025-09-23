# Backend
output "state_bucket"   { value = module.s3_backend.bucket_name }
output "dynamodb_table" { value = module.s3_backend.table_name }

# VPC
output "vpc_id"             { value = module.vpc.vpc_id }
output "public_subnet_ids"  { value = module.vpc.public_subnet_ids }
output "private_subnet_ids" { value = module.vpc.private_subnet_ids }

# ECR
output "ecr_repository" { value = module.ecr.repository_url }

# EKS
output "eks_cluster_name" { value = module.eks.cluster_name }
output "eks_cluster_arn"  { value = module.eks.cluster_arn }
output "eks_oidc_issuer"  { value = module.eks.oidc_issuer_url }