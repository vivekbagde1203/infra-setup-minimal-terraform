variable "cluster_name" {
  type = string
  description = "EKS cluster name"
}

variable "subnet_ids" {
  type = list(string)
  description = "Subnets for node group"
}

variable "desired_size" {
  type    = number
  default = 2
}

variable "min_size" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "tags" {
  type    = map(string)
  default = {}
}

