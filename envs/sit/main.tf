module "aurora_postgres" {
  source = "../../modules/aurora-postgres"

  name                             = var.name
  environment                      = var.environment
  vpc_id                           = var.vpc_id
  subnet_ids                       = var.subnet_ids
  allowed_cidr_blocks              = var.allowed_cidr_blocks
  allowed_security_group_ids       = var.allowed_security_group_ids
  engine_version                   = var.engine_version
  parameter_group_family           = var.parameter_group_family
  database_name                    = var.database_name
  master_username                  = var.master_username
  instance_class                   = var.instance_class
  instance_count                   = var.instance_count
  backup_retention_period          = var.backup_retention_period
  preferred_backup_window          = var.preferred_backup_window
  preferred_maintenance_window     = var.preferred_maintenance_window
  deletion_protection              = var.deletion_protection
  skip_final_snapshot              = var.skip_final_snapshot
  storage_encrypted                = var.storage_encrypted
  kms_key_id                       = var.kms_key_id
  apply_immediately                = var.apply_immediately
  performance_insights_enabled     = var.performance_insights_enabled
  performance_insights_kms_key_id  = var.performance_insights_kms_key_id
  monitoring_interval              = var.monitoring_interval
  create_monitoring_role           = var.create_monitoring_role
  monitoring_role_arn              = var.monitoring_role_arn
  db_connect_roles                 = var.db_connect_roles
  cluster_parameters               = var.cluster_parameters
  instance_parameters              = var.instance_parameters
  tags                             = merge(var.tags, { Environment = var.environment })
}
