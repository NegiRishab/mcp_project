output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "alb_dns_name" {
  description = "Public DevSync URL."
  value       = aws_lb.app.dns_name
}

output "app_instance_ids" {
  value = aws_instance.app[*].id
}

output "mongo_instance_id" {
  value = aws_instance.mongo.id
}

output "mongo_private_ip" {
  value = aws_instance.mongo.private_ip
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "rds_port" {
  value = aws_db_instance.postgres.port
}

output "generated_database_password" {
  description = "Generated password; it is stored in local Terraform state."
  value       = random_password.postgres.result
  sensitive   = true
}
