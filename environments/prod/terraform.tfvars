# Production Environment Configuration
project_name = "my-webapp"
app_name     = "node-api"
environment  = "prod"
aws_region   = "us-east-1"

# Application Configuration
app_port = 3000

# ECS Configuration
ecs_task_cpu                      = 1024     # 1 vCPU
ecs_task_memory                   = 2048     # 2 GB
ecs_service_desired_count         = 3        # Number of tasks
health_check_grace_period_seconds = 300      # 5 minutes

# Auto Scaling Configuration
enable_autoscaling           = true
autoscaling_min_capacity     = 3
autoscaling_max_capacity     = 15
autoscaling_cpu_target       = 60    # Target CPU utilization %
autoscaling_memory_target    = 70    # Target memory utilization %

# Cost Optimization
enable_fargate_spot     = false      # Disable for production stability
single_nat_gateway      = false      # Use multiple NAT Gateways for HA
enable_vpc_endpoints    = true       # Enable for private deployments

# Database Configuration (RDS PostgreSQL)
db_instance_class        = "db.r6g.large"   # Production instance
db_allocated_storage     = 100              # GB
db_max_allocated_storage = 1000             # GB (auto-scaling limit)
db_engine_version        = "15.4"
db_name                  = "appdb"
db_username              = "postgres"

# Database Backup & Maintenance
backup_retention_period = 30                   # 30 days
backup_window          = "03:00-04:00"         # UTC
maintenance_window     = "sun:04:00-sun:05:00" # UTC
deletion_protection    = true                  # Prevent accidental deletion
skip_final_snapshot    = false                 # Create final snapshot on destroy

# Monitoring & Logging
performance_insights_enabled = true
monitoring_interval          = 60              # Enhanced monitoring interval
log_retention_in_days        = 90              # CloudWatch logs retention

# Load Balancer Configuration
# certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"
enable_alb_deletion_protection = true
enable_alb_access_logs         = true
enable_sticky_sessions         = false

# Health Check Configuration
health_check_path                = "/health"
health_check_healthy_threshold   = 2
health_check_unhealthy_threshold = 2
health_check_timeout             = 5
health_check_interval            = 30
health_check_matcher             = "200"

# WAF Configuration
waf_rate_limit = 2000    # Requests per 5-minute period (stricter for prod)