variable "environment" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "cluster_version" {
  type    = string
  default = "1.30"
}

variable "cluster_endpoint_public_access" {
  type    = bool
  default = false
}

variable "external_secrets_namespace" {
  type    = string
  default = "external-secrets"
}

variable "external_secrets_service_account_name" {
  type    = string
  default = "external-secrets"
}

variable "ebs_csi_namespace" {
  type    = string
  default = "kube-system"
}

variable "ebs_csi_service_account_name" {
  type    = string
  default = "ebs-csi-controller-sa"
}

variable "ingress_namespace" {
  type    = string
  default = "ingress-nginx"
}

variable "ingress_service_account_name" {
  type    = string
  default = "ingress-nginx"
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "private_subnets" {
  type = list(string)
}

variable "public_subnets" {
  type = list(string)
}

variable "single_nat_gateway" {
  type    = bool
  default = true
}

variable "node_instance_types" {
  type    = list(string)
  default = ["m6i.large"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 4
}

variable "tags" {
  type    = map(string)
  default = {}
}
