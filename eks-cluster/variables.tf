variable "cluster_name" {
  type = string
  description = "EKS cluster name"
}

variable "vpc_id" {
  type = string
  description = "VPC id where EKS will be deployed"
}

variable "subnet_ids" {
  type = list(string)
  description = "List of subnet ids for the cluster (public+private)"
}

variable "kubernetes_version" {
  type    = string
  default = "1.30"
  description = "Kubernetes version for EKS"
}

variable "tags" {
  type    = map(string)
  default = {}
  description = "Tags to apply to EKS resources"
}

