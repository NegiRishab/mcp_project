data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "random_password" "mongo" {
  length  = 28
  special = false
}

resource "random_password" "redis" {
  length  = 28
  special = false
}

resource "random_password" "jwt" {
  length  = 48
  special = false
}

resource "random_password" "postgres" {
  length  = 28
  special = false
}

resource "aws_instance" "mongo" {
  ami                    = data.aws_ssm_parameter.al2023_ami.value
  instance_type          = var.mongo_instance_type
  subnet_id              = var.private_subnet_ids[0]
  vpc_security_group_ids = [var.data_security_group]
  iam_instance_profile   = var.instance_profile

  user_data = templatefile("${path.module}/../user_data/data.sh.tftpl", {
    compose_url    = "https://raw.githubusercontent.com/NegiRishab/mcp_project/main/deployment/database-compose.yml"
    mongo_username = "devsyncmongo"
    mongo_password = random_password.mongo.result
    redis_password = random_password.redis.result
    ebs_volume_id  = aws_ebs_volume.mongo.id
  })

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 12
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = "${var.name}-mongo-redis" }
}

resource "aws_ebs_volume" "mongo" {
  availability_zone = var.availability_zones[0]
  size              = var.mongo_volume_size
  type              = "gp3"
  encrypted         = true
  tags              = { Name = "${var.name}-mongo-data" }
}

resource "aws_volume_attachment" "mongo" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.mongo.id
  instance_id = aws_instance.mongo.id
}

resource "aws_db_subnet_group" "postgres" {
  name       = "${var.name}-db-subnets"
  subnet_ids = var.private_subnet_ids
  tags       = { Name = "${var.name}-db-subnets" }
}

resource "aws_db_instance" "postgres" {
  identifier                 = "${var.name}-postgres"
  engine                     = "postgres"
  instance_class             = var.db_instance_class
  allocated_storage          = 20
  max_allocated_storage      = 30
  storage_type               = "gp3"
  storage_encrypted          = true
  db_name                    = var.db_name
  username                   = var.db_username
  password                   = random_password.postgres.result
  port                       = 5432
  db_subnet_group_name       = aws_db_subnet_group.postgres.name
  vpc_security_group_ids     = [var.rds_security_group]
  publicly_accessible        = false
  multi_az                   = false
  backup_retention_period    = 0
  auto_minor_version_upgrade = true
  apply_immediately          = true
  deletion_protection        = false
  skip_final_snapshot        = true
  delete_automated_backups   = true

  tags = { Name = "${var.name}-postgres" }
}
