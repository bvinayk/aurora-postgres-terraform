variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
}

variable "name" {
  description = "Application or workload name prefix."
  type        = string
  default     = "platform"
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "Target VPC ID."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for Aurora."
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to the DB."
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect to the DB."
  type        = list(string)
  default     = []
}

variable "engine_version" {
  description = "Aurora PostgreSQL engine version."
  type        = string
  default     = "15.4"
}

variable "parameter_group_family" {
  description = "Aurora PostgreSQL parameter group family."
  type        = string
  default     = "aurora-postgresql15"
}

variable "database_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Cluster master username."
  type        = string
  default     = "dbadmin"
}

variable "instance_class" {
  description = "Aurora instance class."
  type        = string
  default     = "db.r6g.large"
}

variable "instance_count" {
  description = "Number of instances."
  type        = number
  default     = 1
}

variable "backup_retention_period" {
  description = "Backup retention in days."
  type        = number
  default     = 7
}

variable "preferred_backup_window" {
  description = "Preferred backup window."
  type        = string
  default     = "03:00-04:00"
}

variable "preferred_maintenance_window" {
  description = "Preferred maintenance window."
  type        = string
  default     = "sun:04:00-sun:05:00"
}

variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy."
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

variable "performance_insights_enabled" {
  description = "Enable Performance Insights."
  type        = bool
  default     = true
}

variable "performance_insights_kms_key_id" {
  description = "Optional KMS key for Performance Insights."
  type        = string
  default     = null
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds."
  type        = number
  default     = 60
}

variable "create_monitoring_role" {
  description = "Create an enhanced monitoring IAM role."
  type        = bool
  default     = true
}

variable "monitoring_role_arn" {
  description = "Existing enhanced monitoring role ARN."
  type        = string
  default     = null
}

variable "db_connect_roles" {
  description = "Map of IAM role names to database usernames for IAM DB auth."
  type        = map(string)
  default     = {}
}

variable "cluster_parameters" {
  description = "Custom cluster parameters."
  type        = map(string)
  default     = {}
}

variable "instance_parameters" {
  description = "Custom instance parameters."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
