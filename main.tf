# A three-tier network: the internet reaches the load balancer, the load balancer
# reaches the app, the app reaches the database, and nothing can skip a step.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.name
  cidr = var.cidr
  azs  = var.azs

  public_subnets   = [for i, _ in var.azs : cidrsubnet(var.cidr, 8, i)]
  private_subnets  = [for i, _ in var.azs : cidrsubnet(var.cidr, 8, i + 10)]
  database_subnets = [for i, _ in var.azs : cidrsubnet(var.cidr, 8, i + 20)]

  enable_nat_gateway     = true
  single_nat_gateway     = !var.high_availability
  one_nat_gateway_per_az = var.high_availability

  # Without this, database subnets share the private route table and get a route to the internet.
  create_database_subnet_route_table = true

  # Take away every rule from the default security group, so nothing uses it by accident.
  manage_default_security_group  = true
  default_security_group_ingress = []
  default_security_group_egress  = []
}

resource "aws_security_group" "tier" {
  for_each    = toset(["web", "app", "db"])
  name        = "${var.name}-${each.key}"
  description = "${each.key} tier"
  vpc_id      = module.vpc.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "https_from_internet" {
  security_group_id = aws_security_group.tier["web"].id
  description       = "HTTPS from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_web" {
  security_group_id            = aws_security_group.tier["app"].id
  description                  = "App port, from the web tier only"
  referenced_security_group_id = aws_security_group.tier["web"].id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.tier["db"].id
  description                  = "PostgreSQL, from the app tier only"
  referenced_security_group_id = aws_security_group.tier["app"].id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "web_to_app" {
  security_group_id            = aws_security_group.tier["web"].id
  description                  = "To the app tier"
  referenced_security_group_id = aws_security_group.tier["app"].id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_out" {
  security_group_id = aws_security_group.tier["app"].id
  description       = "Updates, APIs and the database"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
