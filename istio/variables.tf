// modules/istio/variables.tf
variable "cluster_endpoint" {
  type        = string
  description = "EKS cluster endpoint"
}

variable "cluster_ca" {
  type        = string
  description = "base64 encoded cluster CA data (from eks module output)"
}

variable "cluster_token" {
  type        = string
  description = "Token to access the cluster (aws_eks_cluster_auth.cluster.token)"
}

variable "istio_version" {
  type        = string
  default     = "1.27.3"
  description = "Istio chart version to install (chart appVersion follows)"
}

variable "force_cleanup" {
  type        = bool
  default     = true
  description = "Toggle to force the cleanup step to run on plan/app changes"
}

variable "namespaces_to_label" {
  type        = list(string)
  default     = []
  description = "List of namespace names which terraform will create/label with istio-injection=enabled (optional)"
}

variable "namespace_labels" {
  type        = map(map(string))
  default     = {}
  description = "Optional map of extra labels per namespace e.g. { dev = { team = \"devops\" } }"
}

