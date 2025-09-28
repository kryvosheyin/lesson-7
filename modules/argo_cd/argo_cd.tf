resource "kubernetes_namespace" "ns" {
  metadata { name = var.namespace }
}

resource "helm_release" "argocd" {
  name       = var.release_name
  namespace  = var.namespace
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version

  wait    = true
  timeout = 1200

  values = [yamlencode({
    server = {
      service = { type = var.service_type }  # exposes UI via LB; use ClusterIP if you prefer port-forward
      # extraArgs = ["--insecure"]           # uncomment if you want HTTP behind LB for quick demo
    }
    configs = {
      cm = {
        "timeout.reconciliation" = "30s"     # faster re-syncs for demo
      }
    }
  })]

  depends_on = [kubernetes_namespace.ns]
}

# Create an Argo CD Application that tracks your Helm chart in Git
resource "kubernetes_manifest" "django_app" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"
    metadata   = {
      name      = var.app_name
      namespace = var.namespace
      labels    = { app = var.app_name }
    }
    spec = {
      project = var.app_project
      source = {
        repoURL        = var.repo_url
        path           = var.repo_path
        targetRevision = var.target_revision
        helm = {}  # put overrides/parameters later if needed
      }
      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = var.app_namespace
      }
      syncPolicy = {
        automated = { prune = true, selfHeal = true }
        syncOptions = ["CreateNamespace=true"]
      }
    }
  }

  depends_on = [helm_release.argocd]
}