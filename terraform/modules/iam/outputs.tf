# Outputs depend on the policy attachments so consumers (cluster, node groups)
# are not created before their roles have the required permissions.

output "cluster_role_arn" {
  description = "ARN of the EKS control plane IAM role."
  value       = aws_iam_role.cluster.arn
  depends_on  = [aws_iam_role_policy_attachment.cluster]
}

output "node_role_arn" {
  description = "ARN of the worker node IAM role."
  value       = aws_iam_role.node.arn
  depends_on  = [aws_iam_role_policy_attachment.node]
}

output "node_role_name" {
  description = "Name of the worker node IAM role."
  value       = aws_iam_role.node.name
  depends_on  = [aws_iam_role_policy_attachment.node]
}
