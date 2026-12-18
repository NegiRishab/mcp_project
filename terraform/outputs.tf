output "vpc_id" {
  value = module.networking.vpc_id
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
}

output "alb_dns_name" {
  description = "Public DevSync URL."
  value       = module.compute.alb_dns_name
}

output "app_instance_ids" {
  value = module.compute.app_instance_ids
}

output "mongo_instance_id" {
  value = module.database.mongo_instance_id
}

output "mongo_private_ip" {
  value = module.database.mongo_private_ip
}

output "rds_endpoint" {
  value = module.database.rds_endpoint
}

output "rds_port" {
  value = module.database.rds_port
}

output "cloudwatch_dashboard_name" {
  value = module.monitoring.dashboard_name
}

output "cloudwatch_alarm_names" {
  value = module.monitoring.alarm_names
}

output "incident_agent_name" {
  value = module.monitoring.incident_agent_name
}

output "incident_topic_arn" {
  value = module.monitoring.incident_topic_arn
}

output "alarm_event_rule_name" {
  value = module.monitoring.alarm_event_rule_name
}
