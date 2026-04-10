# Aurora PostgreSQL + GitHub Actions Terraform Codebase

This repository provisions an **Amazon Aurora PostgreSQL** cluster with **IAM database authentication enabled** and uses **separate GitHub Actions workflows per environment**:

- `dev`
- `sit`
- `sat`
- `production`

Each environment is deployed independently from its own Terraform root and its own workflow, so you can create or update one environment without touching the others.

## Repository layout

```text
.
├── .github/workflows/
│   ├── terraform-dev.yml
│   ├── terraform-sit.yml
│   ├── terraform-sat.yml
│   └── terraform-production.yml
├── envs/
│   ├── dev/
│   ├── sit/
│   ├── sat/
│   └── production/
└── modules/
    └── aurora-postgres/
```

## What the Terraform module creates

- Aurora PostgreSQL cluster
- Aurora cluster instances
- DB subnet group
- Security group and ingress rules
- Cluster and instance parameter groups
- Enhanced monitoring IAM role
- IAM policies for `rds-db:connect` and attachment to application IAM roles
- Managed master password in AWS Secrets Manager

## IAM database authentication

The module enables IAM auth using:

```hcl
iam_database_authentication_enabled = true
```

It also creates an IAM policy per entry in `db_connect_roles`, then attaches that policy to the matching IAM role.

Example:

```hcl
db_connect_roles = {
  "app-dev-role"       = "app_user"
  "reporting-dev-role" = "readonly_user"
}
```

That grants the IAM roles permission to connect as the PostgreSQL users `app_user` and `readonly_user`.

### Important database step

Terraform can enable IAM auth on the cluster and grant IAM permissions, but **you still need to create the DB users/roles inside PostgreSQL** and grant them `rds_iam`.

Example SQL to run after the cluster is created:

```sql
CREATE USER app_user;
GRANT rds_iam TO app_user;

CREATE USER readonly_user;
GRANT rds_iam TO readonly_user;
```

Add any schema/database privileges you need after that.

## Environment setup

For each environment:

1. Copy `terraform.tfvars.example` to `terraform.tfvars`
2. Replace placeholder VPC, subnet, security group, and tag values
3. Configure backend settings through GitHub Actions variables or local backend config

Example:

```bash
cp envs/dev/terraform.tfvars.example envs/dev/terraform.tfvars
```

## GitHub Actions setup

Each workflow assumes AWS access through **GitHub OIDC** and uses the S3 backend with native lockfile locking (`use_lockfile = true`), not DynamoDB locking.

### Required GitHub environment configuration

Create GitHub environments named exactly:

- `dev`
- `sit`
- `sat`
- `production`

For each GitHub environment, define:

#### Variables

- `AWS_REGION`
- `TF_STATE_BUCKET`

#### Secrets

- `AWS_ROLE_TO_ASSUME`
- `TF_VARS`

The workflow uses these values to:

- authenticate to AWS
- initialize the Terraform S3 backend with native S3 lockfile locking
- materialize `terraform.auto.tfvars` from the `TF_VARS` secret
- run plan/apply/destroy for only that environment

## Workflow behavior

Each environment has its own workflow file:

- `terraform-dev.yml`
- `terraform-sit.yml`
- `terraform-sat.yml`
- `terraform-production.yml`

Supported manual actions:

- `plan`
- `apply`
- `destroy`

On pull requests, the workflow runs a validation + plan for the affected environment.

### Example `TF_VARS` secret content

Store the environment HCL in the `TF_VARS` secret for each GitHub environment:

```hcl
aws_region                 = "eu-west-1"
name                       = "platform"
environment                = "dev"
vpc_id                     = "vpc-xxxxxxxx"
subnet_ids                 = ["subnet-aaaaaaa", "subnet-bbbbbbb", "subnet-ccccccc"]
allowed_security_group_ids = ["sg-xxxxxxxx"]
instance_class             = "db.r6g.large"
instance_count             = 1

db_connect_roles = {
  "app-dev-role"       = "app_user"
  "reporting-dev-role" = "readonly_user"
}

tags = {
  Application = "platform"
  Owner       = "platform-team"
}
```

### Example backend.hcl

```hcl
bucket       = "your-terraform-state-bucket"
key          = "aurora-postgres/dev/terraform.tfstate"
region       = "eu-west-1"
encrypt      = true
use_lockfile = true
```

## Local usage

Example for `dev`:

```bash
cd envs/dev
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

## Notes

- `production` should usually keep `deletion_protection = true`
- `skip_final_snapshot = false` is recommended outside ephemeral environments
- `parameter_group_family` must match the major PostgreSQL version you choose
- Aurora requires at least two subnets in different AZs for the subnet group

## Suggested next improvements

- add separate KMS keys per environment
- add CloudWatch alarms
- add RDS proxy if applications need connection pooling
- add reusable shared workflow wrapper if you want to reduce YAML duplication later
