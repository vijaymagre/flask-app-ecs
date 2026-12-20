# State is stored locally by default. For team use, store it remotely in S3 with
# locking by uncommenting this block (the bucket must already exist), then run
# `terraform init -migrate-state`.
#
# terraform {
#   backend "s3" {
#     bucket       = "my-terraform-state-bucket"
#     key          = "flask-app-ecs/eks/dev/terraform.tfstate"
#     region       = "ap-south-1"
#     encrypt      = true
#     use_lockfile = true
#   }
# }
