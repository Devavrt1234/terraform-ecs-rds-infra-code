# CloudWatch Alarms for ALB Access Logs Monitoring

# High 4xx error rate alarm
resource "aws_cloudwatch_metric_alarm" "alb_high_4xx_errors" {
  count               = var.environment != "dev" ? 1 : 0
  alarm_name          = "${var.project_name}-${var.environment}-alb-high-4xx-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "HTTPCode_Target_4XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Sum"
  threshold           = var.environment == "prod" ? "50" : "100"
  alarm_description   = "This metric monitors ALB 4xx errors"
  alarm_actions       = var.environment == "prod" ? [aws_sns_topic.alb_alerts[0].arn] : []

  dimensions = {
    LoadBalancer = aws_lb.main.arn_suffix
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb-4xx-alarm"
    Environment = var.environment
    Project     = var.project_name
  }
}

# High 5xx error rate alarm
resource "aws_cloudwatch_metric_alarm" "alb_high_5xx_errors" {
  count               = var.environment != "dev" ? 1 : 0
  alarm_name          = "${var.project_name}-${var.environment}-alb-high-5xx-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Sum"
  threshold           = var.environment == "prod" ? "10" : "25"
  alarm_description   = "This metric monitors ALB 5xx errors"
  alarm_actions       = var.environment == "prod" ? [aws_sns_topic.alb_alerts[0].arn] : []

  dimensions = {
    LoadBalancer = aws_lb.main.arn_suffix
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb-5xx-alarm"
    Environment = var.environment
    Project     = var.project_name
  }
}

# High response time alarm
resource "aws_cloudwatch_metric_alarm" "alb_high_response_time" {
  count               = var.environment != "dev" ? 1 : 0
  alarm_name          = "${var.project_name}-${var.environment}-alb-high-response-time"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Average"
  threshold           = var.environment == "prod" ? "2" : "5"
  alarm_description   = "This metric monitors ALB response time"
  alarm_actions       = var.environment == "prod" ? [aws_sns_topic.alb_alerts[0].arn] : []

  dimensions = {
    LoadBalancer = aws_lb.main.arn_suffix
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb-response-time-alarm"
    Environment = var.environment
    Project     = var.project_name
  }
}

# SNS Topic for ALB alerts (prod only)
resource "aws_sns_topic" "alb_alerts" {
  count = var.environment == "prod" ? 1 : 0
  name  = "${var.project_name}-${var.environment}-alb-alerts"

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb-alerts"
    Environment = var.environment
    Project     = var.project_name
  }
}

# CloudWatch Dashboard for ALB metrics
resource "aws_cloudwatch_dashboard" "alb_dashboard" {
  count          = var.environment != "dev" ? 1 : 0
  dashboard_name = "${var.project_name}-${var.environment}-alb-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", aws_lb.main.arn_suffix],
            [".", "HTTPCode_Target_2XX_Count", ".", "."],
            [".", "HTTPCode_Target_4XX_Count", ".", "."],
            [".", "HTTPCode_Target_5XX_Count", ".", "."]
          ]
          view    = "timeSeries"
          stacked = false
          region  = data.aws_region.current.name
          title   = "ALB Request Metrics"
          period  = 300
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", aws_lb.main.arn_suffix]
          ]
          view   = "timeSeries"
          region = data.aws_region.current.name
          title  = "ALB Response Time"
          period = 300
        }
      }
    ]
  })
}

data "aws_region" "current" {}