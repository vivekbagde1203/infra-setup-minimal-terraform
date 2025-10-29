#terraform {
#  required_version = ">= 1.1"
#
#  backend "s3" {
#    bucket         = "my-terraform-state-bucket"
#    key            = "infra/terraform.tfstate"
#    region         = "ap-south-1"
#    dynamodb_table = "terraform-locks"
#    encrypt        = true
#  }
#}


provider "aws" {
  region  = var.region
  profile = "test"
}

# VPC
module "vpc" {
  source        = "./vpc"
  vpc_cidr      = "10.0.0.0/16"
  public_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]
  tags = {
    Project = "eks-lab"
    Owner   = "platform"
  }
}

# EKS Cluster
module "eks_cluster" {
  source       = "./eks-cluster"
  cluster_name = var.cluster_name
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = concat(module.vpc.public_subnets, module.vpc.private_subnets)
  tags         = var.tags
}

# EKS Nodegroup
module "eks_nodegroup" {
  source       = "./eks-managed-nodegroup"
  cluster_name = module.eks_cluster.cluster_name
  subnet_ids   = module.vpc.private_subnets
  tags         = var.tags
}

# IAM for addons
module "iam" {
  source            = "./iam"
  cluster_name      = module.eks_cluster.cluster_name
  oidc_provider     = module.eks_cluster.oidc_provider
  oidc_provider_arn = module.eks_cluster.oidc_provider_arn
  tags = {
    Project = "eks-lab"
    Owner   = "platform"
  }
}

module "istio" {
  source = "./istio"

  cluster_endpoint = module.eks_cluster.cluster_endpoint
  cluster_ca       = module.eks_cluster.cluster_ca
  cluster_token    = data.aws_eks_cluster_auth.cluster.token
  istio_version    = "1.27.3"
}

data "aws_eks_cluster_auth" "cluster" {
  name = module.eks_cluster.cluster_name
}

# Addons
#module "eks_addons" {
#  source                     = "./eks-addons"
#  cluster_name               = module.eks_cluster.cluster_name
#  cluster_ca                 = module.eks_cluster.cluster_ca
#  cluster_endpoint           = module.eks_cluster.cluster_endpoint
#  region                     = var.region
#  calico_enabled             = true
#  cluster_autoscaler_enabled = true
#  ebs_csi_enabled            = true
#
#  autoscaler_role_arn = module.iam.cluster_autoscaler_role_arn
#  ebs_csi_role_arn    = module.iam.ebs_csi_role_arn
#}

# Scripts execution
#resource "null_resource" "update_kubeconfig" {
#  provisioner "local-exec" {
#    command = "bash ./scripts/update-kubeconfig.sh"
#  }
#  depends_on = [module.eks_cluster]
#}
#resource "null_resource" "remove_aws_node" {
#  provisioner "local-exec" {
#    command = "bash ./scripts/remove-aws-node.sh"
#  }
#  depends_on = [module.eks_cluster]
#}
