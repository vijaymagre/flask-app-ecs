output "state_bucket" {
  value = aws_s3_bucket.tfstate.bucket
}

output "terraform_plan_role_arn" {
  value = aws_iam_role.terraform_plan.arn
}

output "terraform_apply_role_arn" {
  value = aws_iam_role.terraform_apply.arn
}

output "deploy_role_arn" {
  value = aws_iam_role.deploy.arn
}

output "github_variables_commands" {
  description = "Run these to configure the GitHub Actions repository variables."
  value       = <<-EOT
    gh variable set AWS_REGION --repo ${var.github_repository} --body ${var.aws_region}
    gh variable set TF_STATE_BUCKET --repo ${var.github_repository} --body ${aws_s3_bucket.tfstate.bucket}
    gh variable set AWS_TF_PLAN_ROLE_ARN --repo ${var.github_repository} --body ${aws_iam_role.terraform_plan.arn}
    gh variable set AWS_TF_APPLY_ROLE_ARN --repo ${var.github_repository} --body ${aws_iam_role.terraform_apply.arn}
    gh variable set AWS_DEPLOY_ROLE_ARN --repo ${var.github_repository} --body ${aws_iam_role.deploy.arn}
  EOT
}
