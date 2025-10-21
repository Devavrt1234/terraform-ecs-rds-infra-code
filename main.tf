# Configure the AWS Provider
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.4"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "terraform"
    }
  }
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

# Networking Module
module "networking" {
  source = "./modules/networking"

  project_name             = var.project_name
  environment              = var.environment
  aws_region              = var.aws_region
  vpc_cidr                = var.vpc_cidr
  public_subnet_cidrs     = var.public_subnet_cidrs
  private_subnet_cidrs    = var.private_subnet_cidrs
  database_subnet_cidrs   = var.database_subnet_cidrs
  enable_nat_gateway      = var.enable_nat_gateway
  single_nat_gateway      = var.single_nat_gateway
  enable_vpc_endpoints    = var.enable_vpc_endpoints
  app_port                = var.app_port
}

# RDS Module
module "rds" {
  source = "./modules/rds"

  project_name                           = var.project_name
  environment                           = var.environment
  db_instance_class                     = var.db_instance_class
  db_allocated_storage                  = var.db_allocated_storage
  db_max_allocated_storage              = var.db_max_allocated_storage
  db_engine_version                     = var.db_engine_version
  db_name                               = var.db_name
  db_username                           = var.db_username
  db_subnet_group_name                  = module.networking.db_subnet_group_name
  security_group_id                     = module.networking.rds_security_group_id
  backup_retention_period               = var.backup_retention_period
  backup_window                         = var.backup_window
  maintenance_window                    = var.maintenance_window
  deletion_protection                   = var.deletion_protection
  skip_final_snapshot                   = var.skip_final_snapshot
  performance_insights_enabled          = var.performance_insights_enabled
  monitoring_interval                   = var.monitoring_interval
  enabled_cloudwatch_logs_exports       = var.enabled_cloudwatch_logs_exports
  log_retention_in_days                 = var.log_retention_in_days
}

# ALB Module
module "alb" {
  source = "./modules/alb"

  project_name                        = var.project_name
  environment                        = var.environment
  vpc_id                             = module.networking.vpc_id
  public_subnet_ids                  = module.networking.public_subnet_ids
  alb_security_group_id              = module.networking.alb_security_group_id
  app_port                           = var.app_port
  certificate_arn                    = var.certificate_arn
  ssl_policy                         = var.ssl_policy
  enable_deletion_protection         = var.enable_alb_deletion_protection
  enable_access_logs                 = var.enable_alb_access_logs
  enable_sticky_sessions             = var.enable_sticky_sessions
  health_check_path                  = var.health_check_path
  health_check_healthy_threshold     = var.health_check_healthy_threshold
  health_check_unhealthy_threshold   = var.health_check_unhealthy_threshold
  health_check_timeout               = var.health_check_timeout
  health_check_interval              = var.health_check_interval
  health_check_matcher               = var.health_check_matcher
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  project_name                        = var.project_name
  environment                        = var.environment
  app_name                           = var.app_name
  app_port                           = var.app_port
  ecs_task_cpu                       = var.ecs_task_cpu
  ecs_task_memory                    = var.ecs_task_memory
  ecs_service_desired_count          = var.ecs_service_desired_count
  health_check_grace_period_seconds  = var.health_check_grace_period_seconds
  private_subnet_ids                 = module.networking.private_subnet_ids
  ecs_security_group_id              = module.networking.ecs_security_group_id
  target_group_arn                   = module.alb.target_group_arn
  alb_listener_arn                   = coalesce(module.alb.https_listener_arn, module.alb.http_dev_listener_arn)
  db_secret_arn                      = module.rds.secrets_manager_secret_arn
  rds_kms_key_arn                    = module.rds.kms_key_arn
  log_retention_in_days              = var.log_retention_in_days
  enable_autoscaling                 = var.enable_autoscaling
  autoscaling_min_capacity           = var.autoscaling_min_capacity
  autoscaling_max_capacity           = var.autoscaling_max_capacity
  autoscaling_cpu_target             = var.autoscaling_cpu_target
  autoscaling_memory_target          = var.autoscaling_memory_target
  autoscaling_scale_in_cooldown      = var.autoscaling_scale_in_cooldown
  autoscaling_scale_out_cooldown     = var.autoscaling_scale_out_cooldown
  enable_fargate_spot                = var.enable_fargate_spot
  fargate_spot_weight                = var.fargate_spot_weight
}

# WAF Module
module "waf" {
  source = "./modules/waf"

  project_name = var.project_name
  environment  = var.environment
  alb_arn      = module.alb.alb_arn
  rate_limit   = var.waf_rate_limit
}

# Monitoring Module
module "monitoring" {
  source = "./modules/monitoring"

  project_name            = var.project_name
  environment            = var.environment
  aws_region             = var.aws_region
  alb_arn_suffix         = module.alb.alb_arn
  target_group_arn_suffix = module.alb.target_group_arn
  ecs_cluster_name       = module.ecs.ecs_cluster_name
  ecs_service_name       = module.ecs.ecs_service_name
  rds_instance_id        = module.rds.db_instance_id
}