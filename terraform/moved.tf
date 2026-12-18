# Preserve existing Terraform state addresses while moving resources into child modules.
# These moves are no-ops for a fresh deployment with no prior state.

moved {
  from = aws_vpc.main
  to   = module.networking.aws_vpc.main
}

moved {
  from = aws_internet_gateway.main
  to   = module.networking.aws_internet_gateway.main
}

moved {
  from = aws_subnet.public
  to   = module.networking.aws_subnet.public
}

moved {
  from = aws_subnet.private
  to   = module.networking.aws_subnet.private
}

moved {
  from = aws_route_table.public
  to   = module.networking.aws_route_table.public
}

moved {
  from = aws_route.public_internet
  to   = module.networking.aws_route.public_internet
}

moved {
  from = aws_route_table_association.public
  to   = module.networking.aws_route_table_association.public
}

moved {
  from = aws_eip.nat
  to   = module.networking.aws_eip.nat
}

moved {
  from = aws_nat_gateway.main
  to   = module.networking.aws_nat_gateway.main
}

moved {
  from = aws_route_table.private
  to   = module.networking.aws_route_table.private
}

moved {
  from = aws_route.private_nat
  to   = module.networking.aws_route.private_nat
}

moved {
  from = aws_route_table_association.private
  to   = module.networking.aws_route_table_association.private
}

moved {
  from = aws_security_group.alb
  to   = module.security.aws_security_group.alb
}

moved {
  from = aws_security_group.app
  to   = module.security.aws_security_group.app
}

moved {
  from = aws_security_group.data
  to   = module.security.aws_security_group.data
}

moved {
  from = aws_security_group.rds
  to   = module.security.aws_security_group.rds
}

moved {
  from = aws_iam_role.ec2
  to   = module.security.aws_iam_role.ec2
}

moved {
  from = aws_iam_role_policy_attachment.ssm
  to   = module.security.aws_iam_role_policy_attachment.ssm
}

moved {
  from = aws_iam_role_policy_attachment.cw_agent
  to   = module.security.aws_iam_role_policy_attachment.cw_agent
}

moved {
  from = aws_iam_instance_profile.ec2
  to   = module.security.aws_iam_instance_profile.ec2
}

moved {
  from = aws_lb.app
  to   = module.compute.aws_lb.app
}

moved {
  from = aws_lb_target_group.app
  to   = module.compute.aws_lb_target_group.app
}

moved {
  from = aws_lb_listener.http
  to   = module.compute.aws_lb_listener.http
}

moved {
  from = aws_instance.app[0]
  to   = module.compute.aws_instance.app[0]
}

moved {
  from = aws_instance.app[1]
  to   = module.compute.aws_instance.app[1]
}

moved {
  from = aws_lb_target_group_attachment.app[0]
  to   = module.compute.aws_lb_target_group_attachment.app[0]
}

moved {
  from = aws_lb_target_group_attachment.app[1]
  to   = module.compute.aws_lb_target_group_attachment.app[1]
}

moved {
  from = aws_instance.mongo
  to   = module.database.aws_instance.mongo
}

moved {
  from = aws_ebs_volume.mongo
  to   = module.database.aws_ebs_volume.mongo
}

moved {
  from = aws_volume_attachment.mongo
  to   = module.database.aws_volume_attachment.mongo
}

moved {
  from = aws_db_subnet_group.postgres
  to   = module.database.aws_db_subnet_group.postgres
}

moved {
  from = aws_db_instance.postgres
  to   = module.database.aws_db_instance.postgres
}

moved {
  from = random_password.mongo
  to   = module.database.random_password.mongo
}

moved {
  from = random_password.redis
  to   = module.database.random_password.redis
}

moved {
  from = random_password.jwt
  to   = module.database.random_password.jwt
}

moved {
  from = random_password.postgres
  to   = module.database.random_password.postgres
}
