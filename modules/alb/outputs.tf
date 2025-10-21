output "alb_id" {
  description = "The ARN of the load balancer"
  value       = aws_lb.main.id
}

output "alb_arn" {
  description = "The ARN of the load balancer"
  value       = aws_lb.main.arn
}

output "alb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "The canonical hosted zone ID of the load balancer"
  value       = aws_lb.main.zone_id
}

output "target_group_arn" {
  description = "The ARN of the target group"
  value       = aws_lb_target_group.app.arn
}

output "target_group_id" {
  description = "The ID of the target group"
  value       = aws_lb_target_group.app.id
}

output "http_listener_arn" {
  description = "The ARN of the HTTP listener"
  value       = aws_lb_listener.http.arn
}

output "https_listener_arn" {
  description = "The ARN of the HTTPS listener"
  value       = var.certificate_arn != "" ? aws_lb_listener.https[0].arn : null
}

output "http_dev_listener_arn" {
  description = "The ARN of the HTTP dev listener"
  value       = var.certificate_arn == "" ? aws_lb_listener.http_dev[0].arn : null
}

output "s3_bucket_name" {
  description = "The name of the S3 bucket for ALB logs"
  value       = aws_s3_bucket.alb_logs.id
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket for ALB logs"
  value       = aws_s3_bucket.alb_logs.arn
}

output "alb_endpoint" {
  description = "The load balancer endpoint URL"
  value       = var.certificate_arn != "" ? "https://${aws_lb.main.dns_name}" : "http://${aws_lb.main.dns_name}"
}