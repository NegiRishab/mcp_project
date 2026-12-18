output "alb_dns_name" {
  value = aws_lb.app.dns_name
}

output "app_instance_ids" {
  value = aws_instance.app[*].id
}
