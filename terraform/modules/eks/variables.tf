variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the control plane (e.g. \"1.33\"). Check the EKS docs for currently supported versions."
  type        = string
}

variable "cluster_role_arn" {
  description = "ARN of the IAM role the EKS control plane assumes."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets for the control plane ENIs. Private subnets are recommended."
  type        = list(string)
}

variable "endpoint_public_access" {
  description = "Expose the Kubernetes API endpoint publicly. The private endpoint is always enabled."
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint. Restrict this to your office/VPN IPs."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enabled_log_types" {
  description = "Control plane log types sent to CloudWatch Logs."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  validation {
    condition = alltrue([
      for t in var.enabled_log_types : contains(["api", "audit", "authenticator", "controllerManager", "scheduler"], t)
    ])
    error_message = "Allowed log types: api, audit, authenticator, controllerManager, scheduler."
  }
}

variable "log_retention_days" {
  description = "Retention in days for the control plane CloudWatch log group."
  type        = number
  default     = 30
}

variable "enable_irsa" {
  description = "Create an IAM OIDC provider for IAM Roles for Service Accounts."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
