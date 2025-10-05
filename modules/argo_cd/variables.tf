variable "name" {
  description = "Helm release name"
  type        = string
  default     = "argo-cd"
}

variable "namespace" {
  description = "K8s namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "Argo CD version of the chart"
  type        = string
  default     = "5.46.4"
}

variable "rds_username" {
  description = "Username for RDS"
  type        = string
}
variable "rds_db_name" {
  description = "Database name for RDS"
  type        = string
}
variable "rds_password" {
  description = "Password for RDS"
  type        = string
  sensitive   = true
}
variable "rds_endpoint" {
  description = "Endpoint for RDS"
  type        = string
}
