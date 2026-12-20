variable "cluster_name" {
  description = "Name of the EKS cluster to attach the node group to."
  type        = string
}

variable "node_group_name" {
  description = "Name of the managed node group."
  type        = string
}

variable "node_role_arn" {
  description = "ARN of the IAM role assumed by the worker nodes."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets to launch nodes in. Use private subnets."
  type        = list(string)
}

variable "kubernetes_version" {
  description = "Kubernetes version for the nodes. Null uses the cluster version."
  type        = string
  default     = null
}

variable "instance_types" {
  description = "EC2 instance types for the nodes."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "capacity_type" {
  description = "ON_DEMAND or SPOT."
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.capacity_type)
    error_message = "capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "ami_type" {
  description = "EKS-optimized AMI type (e.g. AL2023_x86_64_STANDARD, AL2023_ARM_64_STANDARD, BOTTLEROCKET_x86_64)."
  type        = string
  default     = "AL2023_x86_64_STANDARD"
}

variable "disk_size" {
  description = "Root volume size in GiB."
  type        = number
  default     = 20
}

variable "desired_size" {
  description = "Initial number of nodes. Ignored after creation so autoscalers can manage it."
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of nodes."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of nodes."
  type        = number
  default     = 3
}

variable "max_unavailable" {
  description = "Maximum number of nodes unavailable during a rolling update."
  type        = number
  default     = 1
}

variable "labels" {
  description = "Kubernetes labels applied to the nodes."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to the node group."
  type        = map(string)
  default     = {}
}
