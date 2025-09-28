resource "kubernetes_namespace" "ns" {
  metadata { name = var.namespace }
}

resource "helm_release" "jenkins" {
  name       = var.release_name
  namespace  = var.namespace
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  version    = "5.8.92"

  wait         = true
  timeout      = 1200
  replace      = true
  force_update = true
  recreate_pods = true
  atomic       = false

  # Load a real values file (booleans are honored)
  values = [file("${path.module}/values.yaml")]

  # AND force critical flags via 'set' (works across provider versions)
  set = [
    # enforce deployment type & storage off
    { name = "controller.statefulSet",           value = "false" },
    { name = "controller.persistence.enabled",   value = "false" },

    # mirror admin/service in case values.yaml isn't picked for any reason
    { name = "controller.serviceType",           value = "LoadBalancer" },
    { name = "controller.admin.username",        value = var.admin_user },
    { name = "controller.admin.password",        value = var.admin_password },
  ]

  depends_on = [kubernetes_namespace.ns]
}