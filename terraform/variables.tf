variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project_name" {
  type    = string
  default = "devsync-aiops"
}

variable "environment" {
  type    = string
  default = "lab"
}

variable "vpc_cidr" {
  type    = string
  default = "10.50.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.50.1.0/24", "10.50.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDRs are required."
  }
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.50.11.0/24", "10.50.12.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Exactly two private subnet CIDRs are required."
  }
}

variable "app_instance_type" {
  type    = string
  default = "t3.small"
}

variable "mongo_instance_type" {
  type    = string
  default = "t3.small"
}

variable "mongo_volume_size" {
  type    = number
  default = 30
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_name" {
  type    = string
  default = "devsync"
}

variable "db_username" {
  type    = string
  default = "devsyncadmin"
}

variable "allowed_http_cidrs" {
  description = "Restrict this to a trusted public IP /32 when possible."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "notification_email" {
  description = "Optional email endpoint for incident notifications. Confirm the SNS subscription after deployment."
  type        = string
  default     = ""
}

variable "bedrock_model_id" {
  description = "Amazon Bedrock inference profile ID used for incident investigations."
  type        = string
  default     = "apac.amazon.nova-lite-v1:0"
}
