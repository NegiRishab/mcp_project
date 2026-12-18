# Networking module

Owns the VPC, two public and two private subnets across two Availability Zones, internet gateway, NAT gateway, and public/private route tables.

The root module passes the network CIDRs and consumes the VPC, subnet, and AZ outputs. One NAT Gateway is retained as a lab cost/availability trade-off; it is not a highly available egress design.
