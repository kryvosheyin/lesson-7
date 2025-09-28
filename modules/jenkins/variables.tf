variable "namespace" {
  type    = string
  default = "jenkins"
}

variable "release_name" {
  type    = string
  default = "jenkins"
}

variable "chart_version" {
  type    = string
  default = "4.10.2"
}

variable "service_type" {
  type    = string
  default = "LoadBalancer"
}

variable "admin_user" {
  type    = string
  default = "admin"
}

variable "admin_password" {
  type    = string
  default = "admin1234!"
}