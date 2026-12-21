variable "name" {
  type = string
}

variable "app_instance_ids" {
  description = "Application EC2 instance IDs keyed by stable logical names."
  type        = map(string)
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffix" {
  type = string
}

variable "db_instance_identifier" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "notification_email" {
  type    = string
  default = ""
}

variable "bedrock_model_id" {
  type    = string
  default = "apac.amazon.nova-lite-v1:0"
}
