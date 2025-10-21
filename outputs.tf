# Application Endpoint
output "application_url" {
  description = "URL to access the application"
  value       = module.alb.alb_endpoint
}

output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = module.alb.alb_dns_name
}

# Database Information
output "database_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_instance_endpoint
  sensitive   = true
}

output "database_secret_arn" {
  description = "ARN of the database credentials secret"
  value       = module.rds.secrets_manager_secret_arn
}

# ECS Information
output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.ecs.ecs_cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = module.ecs.ecs_service_name
}

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = module.ecs.ecr_repository_url
}

# Networking Information
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.networking.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.networking.public_subnet_ids
}

# Monitoring Information
output "cloudwatch_dashboard_url" {
  description = "URL to the CloudWatch dashboard"
  value       = module.monitoring.cloudwatch_dashboard_url
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for alerts"
  value       = module.monitoring.sns_topic_arn
}

# Security Information
output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL"
  value       = module.waf.web_acl_arn
}

# Deployment Instructions
output "deployment_instructions" {
  description = "Instructions for deploying the application"
  value = <<-EOT
    
    🚀 Deployment Instructions:
    
    1. Build and push Docker image:
       docker build -t ${module.ecs.ecr_repository_url}:latest ./sample-app
       aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${module.ecs.ecr_repository_url}
       docker push ${module.ecs.ecr_repository_url}:latest
    
    2. Update ECS service (if needed):
       aws ecs update-service --cluster ${module.ecs.ecs_cluster_name} --service ${module.ecs.ecs_service_name} --force-new-deployment --region ${var.aws_region}
    
    3. Access your application:
       ${module.alb.alb_endpoint}
    
    4. API Endpoints:
       - Health Check: ${module.alb.alb_endpoint}/health
       - Users API: ${module.alb.alb_endpoint}/api/users
       - Create User: POST ${module.alb.alb_endpoint}/api/users
    
    5. Monitor your application:
       ${module.monitoring.cloudwatch_dashboard_url}
    
    6. Database credentials are stored in AWS Secrets Manager:
       ${module.rds.secrets_manager_secret_arn}
    
    EOT
}