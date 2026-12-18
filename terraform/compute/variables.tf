variable "name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "private_subnet_ids" { type = list(string) }
variable "alb_security_group" { type = string }
variable "app_security_group" { type = string }
variable "instance_profile" { type = string }
variable "app_instance_type" { type = string }
variable "db_name" { type = string }
variable "db_username" { type = string }
variable "db_endpoint" { type = string }
variable "db_password" {
  type      = string
  sensitive = true
}
variable "mongo_private_ip" { type = string }
variable "mongo_username" { type = string }
variable "mongo_password" {
  type      = string
  sensitive = true
}
variable "redis_password" {
  type      = string
  sensitive = true
}
variable "jwt_secret" {
  type      = string
  sensitive = true
}
