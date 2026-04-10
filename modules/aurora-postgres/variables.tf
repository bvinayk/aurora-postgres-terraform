variable "name" {
  description = "Base name used for Aurora resources."
  type        = string
}

variable "environment" {
  description = "Environment name (dev, sit, sat, production)."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the database security group will be created."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the DB subnet group."
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to Aurora on 5432."
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect to Aurora on 5432."
  type        = list(string)
  default     = []
}

variable "engine_version" {
  description = "Aurora PostgreSQL engine version."
  type        = string
  default     = "15.4"
}


variable "parameter_group_family" {
  description = "Aurora PostgreSQL parameter group family, for example aurora-postgresql15."
  type        = string
  default     = "aurora-postgresql15"
}

variable "database_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Master username for the cluster."
  type        = string
  default     = "dbadmin"
}

variable "instance_class" {
  description = "DB instance class for Aurora instances."
  type        = string
  default     = "db.r6g.large"
}

variable "instance_count" {
  description = "Number of Aurora instances to create."
  type        = number
  default     = 1
}

variable "backup_retention_period" {
  description = "Number of days to retain backups."
  type        = number
  default     = 7
}

variable "preferred_backup_window" {
  description = "Preferred backup window in UTC."
  type        = string
  default     = "03:00-04:00"
}

variable "preferred_maintenance_window" {
  description = "Preferred maintenance window in UTC."
  type        = string
  default     = "sun:04:00-sun:05:00"
}

variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot during destroy."
  type        = bool
  default     = false
}

variable "storage_encrypted" {
  description = "Enable storage encryption."
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "Optional KMS key ID/ARN for storage encryption."
  type        = string
  default     = null
}

variable "apply_immediately" {
  description = "Apply changes immediately."
  type        = bool
  default     = false
}

variable "db_port" {
  description = "PostgreSQL port."
  type        = number
  default     = 5432
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights for instances."
  type        = bool
  default     = true
}

variable "performance_insights_kms_key_id" {
  description = "Optional KMS key for Performance Insights."
  type        = string
  default     = null
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds. Set 0 to disable."
  type        = number
  default     = 60
}

variable "create_monitoring_role" {
  description = "Create the RDS enhanced monitoring role."
  type        = bool
  default     = true
}

variable "monitoring_role_arn" {
  description = "Existing monitoring role ARN. Used when create_monitoring_role=false."
  type        = string
  default     = null
}

variable "db_connect_roles" {
  description = <<EOT
Map of IAM role names to database usernames.
A policy allowing rds-db:connect will be created and attached to each IAM role name.
Example:
{
  app-dev-role = "app_user"
  analyst-dev-role = "readonly_user"
}
EOT
  type        = map(string)
  default     = {}
}

variable "cluster_parameters" {
  description = "Custom cluster parameter values."
  type        = map(string)
  default     = {}
}

variable "instance_parameters" {
  description = "Custom instance parameter values."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
