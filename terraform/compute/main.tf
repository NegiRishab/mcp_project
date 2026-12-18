data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_lb" "app" {
  name               = "${var.name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_security_group]
  subnets            = var.public_subnet_ids
  tags               = { Name = "${var.name}-alb" }
}

resource "aws_lb_target_group" "app" {
  name        = "${var.name}-app-tg"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/healthz"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
  }

  tags = { Name = "${var.name}-app-tg" }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

resource "aws_instance" "app" {
  count                  = 2
  ami                    = data.aws_ssm_parameter.al2023_ami.value
  instance_type          = var.app_instance_type
  subnet_id              = var.private_subnet_ids[count.index]
  vpc_security_group_ids = [var.app_security_group]
  iam_instance_profile   = var.instance_profile

  user_data = templatefile("${path.module}/../user_data/app.sh.tftpl", {
    compose_url    = "https://raw.githubusercontent.com/NegiRishab/mcp_project/main/deployment/docker-compose.yml"
    rds_ca_url     = "https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem"
    db_url         = "postgresql://${var.db_username}:${var.db_password}@${var.db_endpoint}:5432/${var.db_name}?sslmode=require"
    mongo_uri      = "mongodb://${var.mongo_username}:${var.mongo_password}@${var.mongo_private_ip}:27017/devsync_chat?authSource=admin"
    redis_url      = "redis://:${var.redis_password}@${var.mongo_private_ip}:6379"
    jwt_secret     = var.jwt_secret
    frontend_url   = "http://${aws_lb.app.dns_name}"
    run_migrations = count.index == 0
  })

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [aws_lb_listener.http]

  tags = { Name = "${var.name}-app-${count.index + 1}" }
}

resource "aws_lb_target_group_attachment" "app" {
  count            = 2
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = aws_instance.app[count.index].id
  port             = 8080
}
