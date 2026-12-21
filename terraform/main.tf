module "networking" {
  source = "./networking"

  name                 = local.name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "security" {
  source = "./security"

  name               = local.name
  vpc_id             = module.networking.vpc_id
  allowed_http_cidrs = var.allowed_http_cidrs
}

module "database" {
  source = "./database"

  name                = local.name
  private_subnet_ids  = module.networking.private_subnet_ids
  availability_zones  = module.networking.availability_zones
  data_security_group = module.security.data_security_group_id
  rds_security_group  = module.security.rds_security_group_id
  instance_profile    = module.security.instance_profile_name
  mongo_instance_type = var.mongo_instance_type
  mongo_volume_size   = var.mongo_volume_size
  db_instance_class   = var.db_instance_class
  db_name             = var.db_name
  db_username         = var.db_username

  depends_on = [module.networking]
}

module "compute" {
  source = "./compute"

  name               = local.name
  vpc_id             = module.networking.vpc_id
  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids
  alb_security_group = module.security.alb_security_group_id
  app_security_group = module.security.app_security_group_id
  instance_profile   = module.security.instance_profile_name
  app_instance_type  = var.app_instance_type

  depends_on = [module.networking]
}

module "monitoring" {
  source = "./monitoring"

  name       = local.name
  aws_region = var.aws_region
  app_instance_ids = {
    app_1 = module.compute.app_instance_ids[0]
    app_2 = module.compute.app_instance_ids[1]
  }
  alb_arn_suffix          = module.compute.alb_arn_suffix
  target_group_arn_suffix = module.compute.target_group_arn_suffix
  db_instance_identifier  = module.database.rds_identifier
  notification_email      = var.notification_email
  bedrock_model_id        = var.bedrock_model_id

  depends_on = [module.compute, module.database]
}

locals {
  name = "${var.project_name}-${var.environment}"
}
