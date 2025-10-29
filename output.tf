output "clusterarn" {
  value = module.iam.cluster_autoscaler_role_arn
}

output "ebsarn" {
  value = module.iam.ebs_csi_role_arn
}

output "clustername" {
  value = module.eks_cluster.cluster_name
}

output "clusterca" {
  value = module.eks_cluster.cluster_ca
}

output "clusterendpoint" {
  value = module.eks_cluster.cluster_endpoint
}

output "oidcprovider" {
  value = module.eks_cluster.oidc_provider
}
output "oidcproviderarn" {
  value = module.eks_cluster.oidc_provider_arn
}


