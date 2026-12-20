terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0"
    }
  }

  # bucket and region are supplied at init time:
  #   terraform init -backend-config=backend.hcl
  backend "s3" {
    key          = "eks/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
