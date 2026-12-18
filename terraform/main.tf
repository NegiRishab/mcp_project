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

  name                 = local.name
  private_subnet_ids   = module.networking.private_subnet_ids
  availability_zones   = module.networking.availability_zones
  data_security_group  = module.security.data_security_group_id
  rds_security_group   = module.security.rds_security_group_id
  instance_profile     = module.security.instance_profile_name
  mongo_instance_type  = var.mongo_instance_type
  mongo_volume_size    = var.mongo_volume_size
  db_instance_class    = var.db_instance_class
  db_name              = var.db_name
  db_username          = var.db_username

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
  db_name            = var.db_name
  db_username        = var.db_username
  db_endpoint        = module.database.rds_endpoint
  db_password        = module.database.postgres_password
  mongo_private_ip   = module.database.mongo_private_ip
  mongo_username     = module.database.mongo_username
  mongo_password     = module.database.mongo_password
  redis_password     = module.database.redis_password
  jwt_secret         = module.database.jwt_secret

  depends_on = [module.networking]
}

locals {
  name = "${var.project_name}-${var.environment}"
}
