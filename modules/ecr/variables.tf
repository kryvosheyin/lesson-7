variable "repository_name" {
  description = "ECR repository name"
  type        = string
}

variable "scan_on_push" {
  description = "Scan images for vulnerabilities upon being pushed to the repository."
  type        = bool
  default     = true
}

variable "image_tag_mutability" {
  type        = string
  description = "IMMUTABLE blocks image tag updates; MUTABLE allows them."
  default     = "MUTABLE"
}

variable "force_delete" {
  type        = bool
  description = "If true, deleting a repo automatically deletes all images inside"
  default     = true
}

variable "repository_policy" {
  type        = string
  description = "repository policy."
  default     = null
}
