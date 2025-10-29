variable "region" {
  default = "ap-south-1"
}
variable "cluster_name" {
  default = "my-eks"
}
variable "tags" {
  type = map(string)
  default = {
    Project = "eks-lab"
    Owner   = "platform"
  }
}

