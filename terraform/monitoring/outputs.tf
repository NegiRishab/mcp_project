output "dashboard_name" {
  value = aws_cloudwatch_dashboard.operations.dashboard_name
}

output "alarm_names" {
  value = concat(
    [for alarm in aws_cloudwatch_metric_alarm.app_cpu : alarm.alarm_name],
    [for alarm in aws_cloudwatch_metric_alarm.app_status_check : alarm.alarm_name],
    [
      aws_cloudwatch_metric_alarm.alb_unhealthy_targets.alarm_name,
      aws_cloudwatch_metric_alarm.alb_target_5xx.alarm_name,
      aws_cloudwatch_metric_alarm.rds_cpu.alarm_name,
      aws_cloudwatch_metric_alarm.rds_free_storage.alarm_name
    ]
  )
}
