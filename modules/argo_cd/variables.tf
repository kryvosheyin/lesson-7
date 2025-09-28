variable "namespace" {
  type    = string
  default = "argocd"
}

variable "release_name" {
  type    = string
  default = "argo-cd"
}

variable "chart_version" {
  type    = string
  default = "5.51.6"
}

variable "service_type" {
  type    = string
  default = "LoadBalancer"
}

variable "app_name" {
  type    = string
  default = "django-app"
}

variable "app_project" {
  type    = string
  default = "default"
}

variable "app_namespace" {
  type    = string
  default = "web"
}

variable "repo_url" {
  type = string
}

variable "repo_path" {
  type    = string
  default = "charts/django-app"
}

variable "target_revision" {
  type    = string
  default = "main"
}