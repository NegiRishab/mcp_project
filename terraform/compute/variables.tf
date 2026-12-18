variable "name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "private_subnet_ids" { type = list(string) }
variable "alb_security_group" { type = string }
variable "app_security_group" { type = string }
variable "instance_profile" { type = string }
variable "app_instance_type" { type = string }
