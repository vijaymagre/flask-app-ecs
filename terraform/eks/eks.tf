data "aws_iam_role" "terraform_plan" {
  name = "${var.project_name}-github-terraform-plan"
}

data "aws_iam_role" "terraform_apply" {
  name = "${var.project_name}-github-terraform-apply"
}

data "aws_iam_role" "deploy" {
  name = "${var.project_name}-github-deploy"
}

locals {
  cluster_admins = concat([data.aws_iam_role.terraform_apply.arn], var.cluster_admin_principal_arns)

  admin_access_entries = {
    for i, arn in local.cluster_admins : "admin-${i}" => {
      principal_arn = arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.project_name
  kubernetes_version = var.kubernetes_version

  endpoint_public_access = true

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets

  # Pin KMS key admins so the key policy doesn't change with whoever runs Terraform.
  kms_key_administrators = local.cluster_admins

  addons = {
    coredns = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.node_instance_types

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size
    }
  }

  enable_cluster_creator_admin_permissions = false

  access_entries = merge(local.admin_access_entries, {
    terraform-plan = {
      principal_arn = data.aws_iam_role.terraform_plan.arn
      policy_associations = {
        view = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
    github-deploy = {
      principal_arn = data.aws_iam_role.deploy.arn
      policy_associations = {
        edit = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
          access_scope = {
            type       = "namespace"
            namespaces = [var.app_namespace]
          }
        }
      }
    }
  })
}

resource "kubernetes_namespace_v1" "app" {
  metadata {
    name = var.app_namespace
  }

  depends_on = [module.eks]
}
