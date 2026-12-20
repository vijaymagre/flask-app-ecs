# Credentials come from the standard AWS chain (env vars, ~/.aws/credentials,
# SSO, or an instance/CI role). Never hardcode access keys here.
provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}
