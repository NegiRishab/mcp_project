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
        type   = "metric"
        x      = 0
        y      = 6 + index * 6
        width  = 8
        height = 6
        properties = {
          title  = "Application EC2 ${instance_id} CPU and memory"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", instance_id],
            ["DevSync/Host", "mem_used_percent", "InstanceId", instance_id, { yAxis = "right" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 6 + index * 6
        width  = 8
        height = 6
        properties = {
          title  = "Application EC2 ${instance_id} root disk"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["DevSync/Host", "disk_used_percent", "InstanceId", instance_id]
          ]
        }
      }
    ]
  ])
}


resource "aws_cloudwatch_dashboard" "operations" {
  dashboard_name = "${var.name}-operations"
  dashboard_body = jsonencode({
    widgets = concat([
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "ALB requests and target response time"
          view   = "timeSeries"
          region = var.aws_region
          period = 300
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix, { stat = "Sum" }],
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { yAxis = "right", stat = "Average" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "ALB unhealthy targets and target 5xx"
          view   = "timeSeries"
          region = var.aws_region
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "UnHealthyHostCount", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.target_group_arn_suffix],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix, "TargetGroup", var.target_group_arn_suffix, { yAxis = "right", stat = "Sum" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 6
        width  = 8
        height = 6
        properties = {
          title  = "RDS PostgreSQL"
          view   = "timeSeries"
          region = var.aws_region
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

data "aws_caller_identity" "current" {}

data "archive_file" "incident_agent" {
  type        = "zip"
  source_dir  = "${path.module}/../../ai-agent/src"
  output_path = "${path.root}/.terraform/devsync-aiops-agent.zip"
}

resource "aws_sns_topic" "incidents" {
  name              = "${var.name}-incidents"
  kms_master_key_id = "alias/aws/sns"
}

resource "aws_sns_topic_subscription" "email" {
  count     = var.notification_email == "" ? 0 : 1
  topic_arn = aws_sns_topic.incidents.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

resource "aws_iam_role" "incident_agent" {
  name = "${var.name}-incident-agent-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "incident_agent_logs" {
  role       = aws_iam_role.incident_agent.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "incident_agent_access" {
  name = "${var.name}-incident-agent-access"
  role = aws_iam_role.incident_agent.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadOnlyDevSyncDiagnostics"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceStatus",
          "cloudwatch:DescribeAlarms",
          "cloudwatch:GetMetricData",
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeTags",
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTargetHealth",
          "rds:DescribeDBInstances"
        ]
        Resource = "*"
      },
      {
        Sid    = "InvokeBedrockAPACProfile"
        Effect = "Allow"
        Action = ["bedrock:InvokeModel"]
        Resource = concat(
          ["arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:inference-profile/${var.bedrock_model_id}"],
          [for destination_region in [
            "ap-northeast-1",
            "ap-northeast-2",
            "ap-northeast-3",
            "ap-south-1",
            "ap-southeast-1",
            "ap-southeast-2"
          ] : "arn:aws:bedrock:${destination_region}::foundation-model/amazon.nova-lite-v1:0"]
        )
      },
      {
        Sid      = "PublishIncidentReport"
        Effect   = "Allow"
        Action   = ["sns:Publish"]
        Resource = aws_sns_topic.incidents.arn
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "incident_agent" {
  name              = "/aws/lambda/${var.name}-incident-agent"
  retention_in_days = 14
}

resource "aws_lambda_function" "incident_agent" {
  function_name                  = "${var.name}-incident-agent"
  description                    = "Investigate DevSync CloudWatch alarm transitions using Bedrock and read-only AWS tools."
  role                           = aws_iam_role.incident_agent.arn
  runtime                        = "python3.12"
  handler                        = "devsync_aiops.lambda_handler.handler"
  filename                       = data.archive_file.incident_agent.output_path
  source_code_hash               = data.archive_file.incident_agent.output_base64sha256
  timeout                        = 180
  memory_size                    = 512
  reserved_concurrent_executions = 1

  environment {
    variables = {
      RESOURCE_NAME_PREFIX    = var.name
      BEDROCK_MODEL_ID        = var.bedrock_model_id
      BEDROCK_MAX_TOOL_ROUNDS = "5"
      SNS_TOPIC_ARN           = aws_sns_topic.incidents.arn
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.incident_agent,
    aws_iam_role_policy_attachment.incident_agent_logs,
    aws_iam_role_policy.incident_agent_access
  ]
}

resource "aws_cloudwatch_event_rule" "alarm_to_agent" {
  name        = "${var.name}-alarm-investigation"
  description = "Invoke the read-only Bedrock investigator when a DevSync alarm enters ALARM."

  event_pattern = jsonencode({
    source        = ["aws.cloudwatch"]
    "detail-type" = ["CloudWatch Alarm State Change"]
    detail = {
      state     = { value = ["ALARM"] }
      alarmName = [{ prefix = var.name }]
    }
  })
}

resource "aws_cloudwatch_event_target" "incident_agent" {
  rule      = aws_cloudwatch_event_rule.alarm_to_agent.name
  target_id = "devsync-bedrock-investigator"
  arn       = aws_lambda_function.incident_agent.arn

  depends_on = [aws_lambda_permission.allow_eventbridge]
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowDevSyncAlarmEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.incident_agent.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.alarm_to_agent.arn
}
