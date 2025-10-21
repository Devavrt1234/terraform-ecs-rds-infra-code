output "db_instance_id" {
  description = "The RDS instance ID"
  value       = aws_db_instance.main.identifier
}

output "db_instance_arn" {
  description = "The ARN of the RDS instance"
  value       = aws_db_instance.main.arn
}

output "db_instance_endpoint" {
  description = "The connection endpoint"
  value       = aws_db_instance.main.endpoint
}

output "db_instance_hosted_zone_id" {
  description = "The hosted zone ID of the DB instance"
  value       = aws_db_instance.main.hosted_zone_id
}

output "db_instance_port" {
  description = "The database port"
  value       = aws_db_instance.main.port
}

output "db_instance_name" {
  description = "The database name"
  value       = aws_db_instance.main.db_name
}

output "db_instance_username" {
  description = "The master username for the database"
  value       = aws_db_instance.main.username
  sensitive   = true
}

output "db_instance_domain" {
  description = "The DB instance domain"
  value       = aws_db_instance.main.domain
}

output "db_instance_domain_iam_role_name" {
  description = "The name of the IAM role used by the DB instance when domain is enabled"
  value       = aws_db_instance.main.domain_iam_role_name
}

output "db_parameter_group_id" {
  description = "The parameter group ID"
  value       = aws_db_parameter_group.main.id
}

output "db_parameter_group_arn" {
  description = "The ARN of the parameter group"
  value       = aws_db_parameter_group.main.arn
}

output "db_option_group_id" {
  description = "The option group ID"
  value       = aws_db_option_group.main.id
}

output "db_option_group_arn" {
  description = "The ARN of the option group"
  value       = aws_db_option_group.main.arn
}

output "secrets_manager_secret_id" {
  description = "The ID of the secrets manager secret"
  value       = aws_secretsmanager_secret.db_credentials.id
}

output "secrets_manager_secret_arn" {
  description = "The ARN of the secrets manager secret"
  value       = aws_secretsmanager_secret.db_credentials.arn
}

output "kms_key_id" {
  description = "The ID of the KMS key used for encryption"
  value       = aws_kms_key.rds.key_id
}

output "kms_key_arn" {
  description = "The ARN of the KMS key used for encryption"
  value       = aws_kms_key.rds.arn
}

output "read_replica_identifier" {
  description = "The identifier of the read replica"
  value       = var.create_read_replica ? aws_db_instance.read_replica[0].identifier : null
}

output "read_replica_endpoint" {
  description = "The endpoint of the read replica"
  value       = var.create_read_replica ? aws_db_instance.read_replica[0].endpoint : null
}

output "enhanced_monitoring_iam_role_arn" {
  description = "The ARN of the IAM role used for enhanced monitoring"
  value       = var.monitoring_interval > 0 ? aws_iam_role.rds_enhanced_monitoring[0].arn : null
}

# Database connection information for ECS tasks
output "database_url" {
  description = "Database URL for application connection"
  value       = "postgresql://${aws_db_instance.main.username}:${random_password.db_password.result}@${aws_db_instance.main.endpoint}:${aws_db_instance.main.port}/${aws_db_instance.main.db_name}"
  sensitive   = true
}

output "db_host" {
  description = "Database host"
  value       = aws_db_instance.main.address
}

output "db_port_output" {
  description = "Database port for environment variables"
  value       = aws_db_instance.main.port
}

output "db_name_output" {
  description = "Database name for environment variables"
  value       = aws_db_instance.main.db_name
}

output "db_username_output" {
  description = "Database username for environment variables"
  value       = aws_db_instance.main.username
  sensitive   = true
}

output "db_password" {
  description = "Database password"
  value       = random_password.db_password.result
  sensitive   = true
}