# IAM role for EKS cluster
resource "aws_iam_role" "eks" {
  # IAM role name for EKS cluster
  name = "${var.cluster_name}-eks-cluster"

  # A policy that allows the EKS service to "assume" this IAM role
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
}

# Binding an IAM role to an AmazonEKSClusterPolicy policy
resource "aws_iam_role_policy_attachment" "eks" {
  # ARN of the policy that grants permissions for the EKS cluster
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"

  # The IAM role to which the policy is attached
  role = aws_iam_role.eks.name
}

# Creating an EKS cluster
resource "aws_eks_cluster" "eks" {
  # Cluster name
  name = var.cluster_name

  # ARN of the IAM role required to manage the cluster
  role_arn = aws_iam_role.eks.arn

  # Network settings (VPC)
  vpc_config {
    endpoint_private_access = true                # Includes private access to the API server
    endpoint_public_access  = true                # Includes public access to the API server
    subnet_ids              = var.subnet_ids      # List of subnets where EKS will operate
  }

  # Configuring access to the EKS cluster
  access_config {
    authentication_mode                         = "API"  # Authentication via API
    bootstrap_cluster_creator_admin_permissions = true   # Grants administrative rights to the user who created the cluster
  }

  # IAM policy dependency for EKS role
  depends_on = [aws_iam_role_policy_attachment.eks]
}
