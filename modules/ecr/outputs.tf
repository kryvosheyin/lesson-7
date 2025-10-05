output "repository_url" {
  description = "URL (hostname/names) for docker push/pull."
  value       = aws_ecr_repository.ecr.repository_url
}

output "repository_arn" {
  description = "ARN of the created repository."
  value       = aws_ecr_repository.ecr.arn
}