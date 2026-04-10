output "cluster_endpoint" {
  value       = module.aurora_postgres.cluster_endpoint
  description = "Writer endpoint."
}

output "reader_endpoint" {
  value       = module.aurora_postgres.reader_endpoint
  description = "Reader endpoint."
}

output "cluster_resource_id" {
  value       = module.aurora_postgres.cluster_resource_id
  description = "Resource ID for IAM DB auth."
}

output "master_user_secret_arn" {
  value       = module.aurora_postgres.master_user_secret_arn
  description = "Secrets Manager ARN for the master password."
}

output "db_security_group_id" {
  value       = module.aurora_postgres.db_security_group_id
  description = "Security group ID attached to Aurora."
}
