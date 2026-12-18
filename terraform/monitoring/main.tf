resource "aws_cloudwatch_metric_alarm" "app_cpu" {
  for_each = toset(var.app_instance_ids)

  alarm_name          = "${var.name}-app-cpu-${replace(each.value, "i-", "")}"
  alarm_description   = "Application EC2 CPU utilization is high."
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "missing"
  dimensions          = { InstanceId = each.value }
}

resource "aws_cloudwatch_metric_alarm" "app_status_check" {
  for_each = toset(var.app_instance_ids)

  alarm_name          = "${var.name}-app-status-${replace(each.value, "i-", "")}"
  alarm_description   = "An application EC2 instance failed a system or instance status check."
  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "missing"
  dimensions          = { InstanceId = each.value }
}

resource "aws_cloudwatch_metric_alarm" "alb_unhealthy_targets" {
  alarm_name          = "${var.name}-alb-unhealthy-targets"
  alarm_description   = "At least one registered application target is unhealthy."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "UnHealthyHostCount"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }
}

resource "aws_cloudwatch_metric_alarm" "alb_target_5xx" {
  alarm_name          = "${var.name}-alb-target-5xx"
  alarm_description   = "Application targets returned server errors."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_Target_5XX_Count"
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 5
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu" {
  alarm_name          = "${var.name}-rds-cpu"
  alarm_description   = "RDS PostgreSQL CPU utilization is high."
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "missing"
  dimensions          = { DBInstanceIdentifier = var.db_instance_identifier }
}

resource "aws_cloudwatch_metric_alarm" "rds_free_storage" {
  alarm_name          = "${var.name}-rds-low-free-storage"
  alarm_description   = "RDS PostgreSQL free storage is below 5 GiB."
  namespace           = "AWS/RDS"
  metric_name         = "FreeStorageSpace"
  statistic           = "Minimum"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 5368709120
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "missing"
  dimensions          = { DBInstanceIdentifier = var.db_instance_identifier }
}

locals {
  app_widgets = flatten([
    for index, instance_id in var.app_instance_ids : [
      {
        type = "metric"
        x = 0
        y = 6 + index * 6
        width = 8
        height = 6
        properties = {
          title = "Application EC2 ${instance_id} CPU and memory"
          view = "timeSeries"
          region = data.aws_region.current.name
          period = 300
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", instance_id],
            ["DevSync/Host", "mem_used_percent", "InstanceId", instance_id, { yAxis = "right" }]
          ]
        }
      },
      {
        type = "metric"
        x = 8
        y = 6 + index * 6
        width = 8
        height = 6
        properties = {
          title = "Application EC2 ${instance_id} root disk"
          view = "timeSeries"
          region = data.aws_region.current.name
          period = 300
          metrics = [
            ["DevSync/Host", "disk_used_percent", "InstanceId", instance_id]
          ]
        }
      }
    ]
  ])
}

data "aws_region" "current" {}

resource "aws_cloudwatch_dashboard" "operations" {
  dashboard_name = "${var.name}-operations"
  dashboard_body = jsonencode({
    widgets = concat([
      {
        type = "metric"
        x = 0
        y = 0
        width = 12
        height = 6
        properties = {
          title = "ALB requests and target response time"
          view = "timeSeries"
          region = data.aws_region.current.name
          period = 300
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix, { stat = "Sum" }],
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { yAxis = "right", stat = "Average" }]
          ]
        }
      },
      {
        type = "metric"
        x = 12
        y = 0
        width = 12
        height = 6
        properties = {
          title = "ALB unhealthy targets and target 5xx"
          view = "timeSeries"
          region = data.aws_region.current.name
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "UnHealthyHostCount", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.target_group_arn_suffix],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { yAxis = "right", stat = "Sum" }]
          ]
        }
      },
      {
        type = "metric"
        x = 16
        y = 6
        width = 8
        height = 6
        properties = {
          title = "RDS PostgreSQL"
          view = "timeSeries"
          region = data.aws_region.current.name
          period = 300
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.db_instance_identifier],
            ["AWS/RDS", "FreeableMemory", "DBInstanceIdentifier", var.db_instance_identifier, { yAxis = "right" }],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.db_instance_identifier, { yAxis = "right", stat = "Maximum" }]
          ]
        }
      }
    ], local.app_widgets)
  })
}
