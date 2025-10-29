// modules/istio/main.tf
terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.8.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.19.0"
    }
  }
}

provider "helm" {
  kubernetes = {
    host                   = var.cluster_endpoint
    cluster_ca_certificate = base64decode(var.cluster_ca)
    token                  = var.cluster_token
  }
}

provider "kubernetes" {
  host                   = var.cluster_endpoint
  cluster_ca_certificate = base64decode(var.cluster_ca)
  token                  = var.cluster_token
}

# ---- Cleanup step: remove stale mutating webhooks that cause the .NativeSidecars error ----
resource "null_resource" "istio_cleanup_webhook" {
  # only run when module changes or when "force_cleanup" toggled
  triggers = {
    istio_version = var.istio_version
    force_cleanup = tostring(var.force_cleanup)
  }

  provisioner "local-exec" {
    command = <<-EOT
      # try known problematic webhook names (ignore-not-found)
      kubectl delete mutatingwebhookconfiguration namespace.sidecar-injector.istio.io --ignore-not-found || true
      kubectl delete mutatingwebhookconfiguration istio-sidecar-injector --ignore-not-found || true
      # small wait for k8s API to settle
      sleep 2
    EOT
    interpreter = ["/bin/bash", "-c"]
  }
}

# ---- Install Istio base (CRDs) ----
resource "helm_release" "istio_base" {
  depends_on = [null_resource.istio_cleanup_webhook]

  name             = "istio-base"
  repository       = "https://istio-release.storage.googleapis.com/charts"
  chart            = "base"
  version          = var.istio_version
  namespace        = "istio-system"
  create_namespace = true

  values = [
    file("${path.module}/values-base.yaml")
  ]
  # wait until CRDs created
  timeout = 600
}

# ---- Install Istiod (control plane) ----
resource "helm_release" "istiod" {
  depends_on = [helm_release.istio_base]

  name       = "istiod"
  repository = "https://istio-release.storage.googleapis.com/charts"
  chart      = "istiod"
  version    = var.istio_version
  namespace  = "istio-system"

  values = [
    file("${path.module}/values-istiod.yaml")
  ]
  timeout = 600
}

# ---- Install Istio ingressgateway ----
resource "helm_release" "istio_ingress" {
  depends_on = [helm_release.istiod]

  name       = "istio-ingressgateway"
  repository = "https://istio-release.storage.googleapis.com/charts"
  chart      = "gateway"
  version    = var.istio_version
  namespace  = "istio-system"

  values = [
    file("${path.module}/values-ingress.yaml")
  ]
  timeout = 600
}

# ---- Optionally label namespaces to enable injection ----
#resource "kubernetes_namespace" "ensure" {
#  for_each = { for ns in var.namespaces_to_label : ns => ns }
#
#  metadata {
#    name = each.key
#    labels = merge(
#      lookup(var.namespace_labels, each.key, {}),
#      { "istio-injection" = "enabled" }
#    )
#  }
#  lifecycle {
#    ignore_changes = [metadata[0].labels]
#  }
#}

