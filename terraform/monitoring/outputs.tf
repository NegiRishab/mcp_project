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

output "incident_agent_name" {
  value = aws_lambda_function.incident_agent.function_name
}

output "incident_topic_arn" {
  value = aws_sns_topic.incidents.arn
}

output "alarm_event_rule_name" {
  value = aws_cloudwatch_event_rule.alarm_to_agent.name
}
