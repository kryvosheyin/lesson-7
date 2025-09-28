output "note" {
  value       = "Use: kubectl -n argocd get svc argocd-server; kubectl -n argocd get applications.argoproj.io"
  description = "Quick Argo CD checks"
}