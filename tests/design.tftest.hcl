# Runs without an AWS account: every AWS answer is simulated.
mock_provider "aws" {}

run "address_plan" {
  assert {
    condition     = output.subnets.public == tolist(["10.20.0.0/24", "10.20.1.0/24"]) && output.subnets.database == tolist(["10.20.20.0/24", "10.20.21.0/24"])
    error_message = "Subnets do not match the design."
  }
}

run "low_cost_uses_one_nat" {
  assert {
    condition     = length(output.nat_gateway_ids) == 1
    error_message = "Expected one shared NAT gateway."
  }
}

run "high_availability_uses_one_nat_per_zone" {
  variables {
    high_availability = true
  }
  assert {
    condition     = length(output.nat_gateway_ids) == 2
    error_message = "Expected one NAT gateway per zone."
  }
}

run "database_has_its_own_routing" {
  assert {
    condition     = length(output.database_route_table_ids) > 0 && length(setintersection(output.database_route_table_ids, output.private_route_table_ids)) == 0
    error_message = "Database subnets must not share the route table that leads to the internet."
  }
}

run "nothing_skips_a_tier" {
  assert {
    condition     = aws_vpc_security_group_ingress_rule.db_from_app.referenced_security_group_id == aws_security_group.tier["app"].id && aws_vpc_security_group_ingress_rule.db_from_app.cidr_ipv4 == null
    error_message = "Only the app tier may reach the database."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.app_from_web.referenced_security_group_id == aws_security_group.tier["web"].id
    error_message = "Only the web tier may reach the app."
  }
}

run "one_zone_is_rejected" {
  command = plan
  variables {
    azs = ["us-east-1a"]
  }
  expect_failures = [var.azs]
}
