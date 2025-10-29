variable "cluster_name" { 
  type = string 
}
variable "cluster_endpoint" { 
  type = string 
}
variable "cluster_ca" { 
  type = string 
}
variable "region" { 
  type = string 
}

variable "calico_enabled" { 
  type = bool 
  default = false 
}
variable "cluster_autoscaler_enabled" { 
  type = bool 
  default = false 
}
variable "ebs_csi_enabled" { 
  type = bool 
  default = false 
}

variable "autoscaler_role_arn" { 
  type = string 
}
variable "ebs_csi_role_arn" { 
  type = string 
}

