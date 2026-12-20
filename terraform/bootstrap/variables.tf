variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix used for resource names. Must match project_name in the eks stack."
  type        = string
  default     = "flask-app"
}

variable "github_repository" {
  description = "GitHub repository (owner/name) allowed to assume the CI/CD roles."
  type        = string
  default     = "vijaymagre/flask-app-ecs"
}

variable "github_environment" {
  description = "GitHub Actions environment that gates apply and deploy jobs."
  type        = string
  default     = "production"
}

variable "create_github_oidc_provider" {
  description = "Set to false if the account already has the token.actions.githubusercontent.com OIDC provider."
  type        = bool
  default     = true
}
