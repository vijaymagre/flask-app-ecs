data "aws_availability_zones" "available" {
  state = "available"

  # Zone IDs where EKS does not allow control plane subnets.
  exclude_zone_ids = ["use1-az3", "usw1-az2", "cac1-az3"]

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  tags = merge(var.tags, {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

module "vpc" {
  source = "../../modules/vpc"

  name                 = "${var.cluster_name}-vpc"
  cidr_block           = var.vpc_cidr
  azs                  = local.azs
  public_subnet_cidrs  = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnet_cidrs = [for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 4, i + 1)]
  single_nat_gateway   = var.single_nat_gateway
  cluster_name         = var.cluster_name
}

module "iam" {
  source = "../../modules/iam"

  cluster_name = var.cluster_name
}

module "eks" {
  source = "../../modules/eks"

  cluster_name        = var.cluster_name
  kubernetes_version  = var.kubernetes_version
  cluster_role_arn    = module.iam.cluster_role_arn
  subnet_ids          = module.vpc.private_subnet_ids
  public_access_cidrs = var.public_access_cidrs
  log_retention_days  = var.log_retention_days
}

module "node_groups" {
  source   = "../../modules/node-group"
  for_each = var.node_groups

  cluster_name       = module.eks.cluster_name
  node_group_name    = each.key
  node_role_arn      = module.iam.node_role_arn
  subnet_ids         = module.vpc.private_subnet_ids
  kubernetes_version = module.eks.cluster_version

  instance_types = each.value.instance_types
  capacity_type  = each.value.capacity_type
  desired_size   = each.value.desired_size
  min_size       = each.value.min_size
  max_size       = each.value.max_size
  disk_size      = each.value.disk_size
  labels         = each.value.labels
}
