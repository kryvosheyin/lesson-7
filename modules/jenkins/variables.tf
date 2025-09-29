variable "kubeconfig" {
  description = "Path to kubeconfig file"
  type        = string
}

variable "cluster_name" {
  description = "The name of the Kubernetes cluster"
  type        = string
}

variable "oidc_provider_arn" {
  description = "Provider OIDC ARN for IRSA"
  type        = string
}

variable "oidc_provider_url" {
  description = "OIDC Provider URL for IRSA"
  type        = string
}

variable "github_username" {
  description = "GitHub username"
  type        = string
  default     = "kryvosheyin"
  sensitive   = true
}

variable "github_token" {
  description = "GitHub Personal Access Token"
  type        = string
  default     = ""
  sensitive   = true
}

variable "github_repo_url" {
  description = "GitHub repository URL"
  type        = string
}
