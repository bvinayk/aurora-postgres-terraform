data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_region" "current" {}

locals {
  cluster_identifier              = "${var.name}-${var.environment}-aurora-pg"
  db_subnet_group_name            = "${local.cluster_identifier}-subnets"
  security_group_name             = "${local.cluster_identifier}-sg"
  cluster_parameter_group_name    = "${local.cluster_identifier}-cluster-pg"
  instance_parameter_group_name   = "${local.cluster_identifier}-instance-pg"
  final_snapshot_identifier       = "${local.cluster_identifier}-final"
  merged_tags = merge(var.tags, {
    Name        = local.cluster_identifier
    Environment = var.environment
    ManagedBy   = "terraform"
  })

  default_cluster_parameters = {
    rds.force_ssl = "1"
  }

  default_instance_parameters = {}

  effective_cluster_parameters  = merge(local.default_cluster_parameters, var.cluster_parameters)
  effective_instance_parameters = merge(local.default_instance_parameters, var.instance_parameters)
}

resource "aws_db_subnet_group" "this" {
  name       = local.db_subnet_group_name
  subnet_ids = var.subnet_ids
  tags       = local.merged_tags
}

resource "aws_security_group" "this" {
  name        = local.security_group_name
  description = "Security group for ${local.cluster_identifier}"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.merged_tags
}

resource "aws_vpc_security_group_ingress_rule" "cidr" {
  for_each          = toset(var.allowed_cidr_blocks)
  security_group_id = aws_security_group.this.id
  from_port         = var.db_port
  to_port           = var.db_port
  ip_protocol       = "tcp"
  cidr_ipv4         = each.value
  description       = "PostgreSQL access from ${each.value}"
}

resource "aws_vpc_security_group_ingress_rule" "sg" {
  for_each                     = toset(var.allowed_security_group_ids)
  security_group_id            = aws_security_group.this.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = each.value
  description                  = "PostgreSQL access from security group ${each.value}"
}

resource "aws_rds_cluster_parameter_group" "this" {
  name        = local.cluster_parameter_group_name
  family      = var.parameter_group_family
  description = "Cluster parameter group for ${local.cluster_identifier}"

  dynamic "parameter" {
    for_each = local.effective_cluster_parameters
    content {
      name  = parameter.key
      value = parameter.value
    }
  }

  tags = local.merged_tags
}

resource "aws_db_parameter_group" "this" {
  name        = local.instance_parameter_group_name
  family      = var.parameter_group_family
  description = "Instance parameter group for ${local.cluster_identifier}"

  dynamic "parameter" {
    for_each = local.effective_instance_parameters
    content {
      name  = parameter.key
      value = parameter.value
    }
  }

  tags = local.merged_tags
}

resource "aws_iam_role" "enhanced_monitoring" {
  count = var.create_monitoring_role ? 1 : 0

  name = "${local.cluster_identifier}-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "monitoring.rds.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.merged_tags
}

resource "aws_iam_role_policy_attachment" "enhanced_monitoring" {
  count = var.create_monitoring_role ? 1 : 0

  role       = aws_iam_role.enhanced_monitoring[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_rds_cluster" "this" {
  cluster_identifier                  = local.cluster_identifier
  engine                              = "aurora-postgresql"
  engine_version                      = var.engine_version
  database_name                       = var.database_name
  master_username                     = var.master_username
  manage_master_user_password         = true
  iam_database_authentication_enabled = true
  port                                = var.db_port
  backup_retention_period             = var.backup_retention_period
  preferred_backup_window             = var.preferred_backup_window
  preferred_maintenance_window        = var.preferred_maintenance_window
  db_subnet_group_name                = aws_db_subnet_group.this.name
  vpc_security_group_ids              = [aws_security_group.this.id]
  db_cluster_parameter_group_name     = aws_rds_cluster_parameter_group.this.name
  storage_encrypted                   = var.storage_encrypted
  kms_key_id                          = var.kms_key_id
  deletion_protection                 = var.deletion_protection
  skip_final_snapshot                 = var.skip_final_snapshot
  final_snapshot_identifier           = var.skip_final_snapshot ? null : local.final_snapshot_identifier
  apply_immediately                   = var.apply_immediately
  copy_tags_to_snapshot               = true
  enabled_cloudwatch_logs_exports     = ["postgresql"]

  tags = local.merged_tags
}

resource "aws_rds_cluster_instance" "this" {
  for_each = {
    for idx in range(var.instance_count) : idx => format("%02d", idx + 1)
  }

  identifier                        = "${local.cluster_identifier}-${each.value}"
  cluster_identifier                = aws_rds_cluster.this.id
  instance_class                    = var.instance_class
  engine                            = aws_rds_cluster.this.engine
  engine_version                    = aws_rds_cluster.this.engine_version
  db_parameter_group_name           = aws_db_parameter_group.this.name
  performance_insights_enabled      = var.performance_insights_enabled
  performance_insights_kms_key_id   = var.performance_insights_kms_key_id
  monitoring_interval               = var.monitoring_interval
  monitoring_role_arn               = var.monitoring_interval > 0 ? (var.create_monitoring_role ? aws_iam_role.enhanced_monitoring[0].arn : var.monitoring_role_arn) : null
  auto_minor_version_upgrade        = true
  apply_immediately                 = var.apply_immediately
  publicly_accessible               = false

  tags = merge(local.merged_tags, {
    Name = "${local.cluster_identifier}-${each.value}"
  })
}

resource "aws_iam_policy" "db_connect" {
  for_each = var.db_connect_roles

  name        = "${local.cluster_identifier}-${each.key}-db-connect"
  description = "Allows ${each.key} to connect to ${local.cluster_identifier} as ${each.value}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["rds-db:connect"]
      Resource = [
        "arn:${data.aws_partition.current.partition}:rds-db:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:dbuser:${aws_rds_cluster.this.cluster_resource_id}/${each.value}"
      ]
    }]
  })

  tags = local.merged_tags
}

resource "aws_iam_role_policy_attachment" "db_connect" {
  for_each = var.db_connect_roles

  role       = each.key
  policy_arn = aws_iam_policy.db_connect[each.key].arn
}
