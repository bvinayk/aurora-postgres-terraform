output "cluster_id" {
  value       = aws_rds_cluster.this.id
  description = "RDS cluster ID."
}

output "cluster_arn" {
  value       = aws_rds_cluster.this.arn
  description = "RDS cluster ARN."
}

output "cluster_endpoint" {
  value       = aws_rds_cluster.this.endpoint
  description = "Writer endpoint for the Aurora cluster."
}

output "reader_endpoint" {
  value       = aws_rds_cluster.this.reader_endpoint
  description = "Reader endpoint for the Aurora cluster."
}

output "port" {
  value       = aws_rds_cluster.this.port
  description = "Database port."
}

output "database_name" {
  value       = aws_rds_cluster.this.database_name
  description = "Initial database name."
}

output "cluster_resource_id" {
  value       = aws_rds_cluster.this.cluster_resource_id
  description = "Cluster resource ID used for IAM DB authentication policies."
}

output "db_security_group_id" {
  value       = aws_security_group.this.id
  description = "Security group ID attached to the cluster."
}

output "master_user_secret_arn" {
  value       = aws_rds_cluster.this.master_user_secret[0].secret_arn
  description = "Secrets Manager ARN for the managed master user password."
}

output "iam_db_connect_policy_arns" {
  value       = { for k, v in aws_iam_policy.db_connect : k => v.arn }
  description = "Map of IAM role names to the created rds-db:connect policy ARNs."
}
