variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Used as the EKS cluster name, ECR repository name and resource prefix. Must match the bootstrap stack."
  type        = string
  default     = "flask-app"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version."
  type        = string
  default     = "1.36"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "single_nat_gateway" {
  description = "Use one shared NAT gateway (cheaper) instead of one per AZ (highly available)."
  type        = bool
  default     = true
}

variable "node_instance_types" {
  description = "Instance types for the managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "app_namespace" {
  description = "Kubernetes namespace the application is deployed to. Must match k8s/kustomization.yaml."
  type        = string
  default     = "flask-app"
}

variable "cluster_admin_principal_arns" {
  description = "Extra IAM user/role ARNs (e.g. your own) that get cluster-admin access to EKS."
  type        = list(string)
  default     = []
}
