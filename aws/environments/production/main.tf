data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  environment = "production"
  name        = "${var.project_name}-${local.environment}"
  azs         = slice(data.aws_availability_zones.available.names, 0, 2)
  tags = {
    Project     = var.project_name
    Environment = local.environment
    Env         = "prod"
    CostCenter  = var.cost_center
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source          = "../../modules/vpc"
  name            = local.name
  cidr_block      = var.vpc_cidr
  public_subnets  = { (local.azs[0]) = "10.1.1.0/24", (local.azs[1]) = "10.1.2.0/24" }
  private_subnets = { (local.azs[0]) = "10.1.11.0/24", (local.azs[1]) = "10.1.12.0/24" }
  tags            = local.tags
}

module "security_groups" {
  source = "../../modules/security-groups"
  name   = local.name
  vpc_id = module.vpc.vpc_id
  tags   = local.tags
}

module "secrets" {
  source                  = "../../modules/secrets"
  name                    = local.name
  recovery_window_in_days = var.secret_recovery_window_days
  tags                    = local.tags
}

module "s3" {
  source        = "../../modules/s3"
  name          = local.name
  force_destroy = !var.deletion_protection
  tags          = local.tags
}

module "ecr" {
  source       = "../../modules/ecr"
  name         = local.name
  force_delete = !var.deletion_protection
  tags         = local.tags
}

module "ec2" {
  source            = "../../modules/ec2"
  name              = "${local.name}-vm"
  instance_type     = var.ec2_instance_type
  subnet_id         = module.vpc.private_subnet_ids[0]
  security_group_id = module.security_groups.compute_security_group_id
  tags              = local.tags
}

module "eks" {
  source                       = "../../modules/eks"
  name                         = "${local.name}-eks"
  subnet_ids                   = module.vpc.private_subnet_ids
  security_group_id            = module.security_groups.compute_security_group_id
  node_instance_type           = var.eks_node_instance_type
  desired_nodes                = var.eks_desired_nodes
  min_nodes                    = var.eks_min_nodes
  max_nodes                    = var.eks_max_nodes
  endpoint_public_access_cidrs = var.eks_endpoint_cidrs
  tags                         = local.tags
}

module "rds" {
  source                = "../../modules/rds"
  name                  = "${local.name}-postgres"
  subnet_ids            = module.vpc.private_subnet_ids
  security_group_id     = module.security_groups.database_security_group_id
  username              = module.secrets.username
  password              = module.secrets.password
  instance_class        = var.rds_instance_class
  multi_az              = var.rds_multi_az
  deletion_protection   = var.deletion_protection
  backup_retention_days = var.rds_backup_retention_days
  tags                  = local.tags
}

module "monitoring" {
  source      = "../../modules/monitoring"
  name        = local.name
  instance_id = module.ec2.instance_id
  tags        = local.tags
}
