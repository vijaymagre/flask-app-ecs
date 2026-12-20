output "node_group_arn" {
  description = "ARN of the managed node group."
  value       = aws_eks_node_group.this.arn
}

output "node_group_id" {
  description = "ID of the managed node group (cluster_name:node_group_name)."
  value       = aws_eks_node_group.this.id
}

output "node_group_status" {
  description = "Status of the managed node group."
  value       = aws_eks_node_group.this.status
}
