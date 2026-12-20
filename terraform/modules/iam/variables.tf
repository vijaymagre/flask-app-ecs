variable "cluster_name" {
  description = "EKS cluster name, used as the IAM role name prefix."
  type        = string
}

variable "enable_ssm_on_nodes" {
  description = "Attach AmazonSSMManagedInstanceCore to nodes so they can be reached via SSM Session Manager instead of SSH."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
