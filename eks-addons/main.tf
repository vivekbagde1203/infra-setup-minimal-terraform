provider "helm" {
  kubernetes =  {
    host                   = var.cluster_endpoint
    cluster_ca_certificate = base64decode(var.cluster_ca)
    #config_path = pathexpand("~/.kube/config")
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", var.cluster_name, "--region", var.region, "--profile", "test"]
    }
  }
}

resource "helm_release" "calico" {
  count              = var.calico_enabled ? 1 : 0
  name               = "calico"
  repository         = "https://projectcalico.docs.tigera.io/charts"
  chart              = "tigera-operator"
  version            = "v3.27.2"
  namespace          = "tigera-operator"
  create_namespace   = true
  values             = [file("${path.module}/helm/tigera-operator/values.yaml")]
}

resource "helm_release" "cluster_autoscaler" {
  count            = var.cluster_autoscaler_enabled ? 1 : 0
  name             = "cluster-autoscaler"
  repository       = "https://kubernetes.github.io/autoscaler"
  chart            = "cluster-autoscaler"
  namespace        = "kube-system"
  values           = [file("${path.module}/helm/cluster-autoscaler/values.yaml")]
  set = [  
    {
    name  = "autoDiscovery.clusterName"
    value = var.cluster_name
    },
    {
    name  = "awsRegion"
    value = var.region
    },
    {
    name  = "rbac.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = var.autoscaler_role_arn
    }
  ]
}

resource "helm_release" "ebs_csi" {
  count            = var.ebs_csi_enabled ? 1 : 0
  name             = "aws-ebs-csi-driver"
  repository       = "https://kubernetes-sigs.github.io/aws-ebs-csi-driver"
  chart            = "aws-ebs-csi-driver"
  namespace        = "kube-system"
  values           = [file("${path.module}/helm/aws-ebs-csi-driver/values.yaml")]
}


# modules/argocd/main.tf
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "5.39.0"                   # pin
  namespace        = "argocd"
  create_namespace = true
  values = [file("${path.module}/helm/argocd/values.yaml")]

  # optional prevent_destroy in prod
  #lifecycle { prevent_destroy = false }
}


