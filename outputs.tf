output "vpc_id" {
  value = module.vpc.vpc_id
}

output "subnets" {
  description = "Address plan for each tier"
  value = {
    public   = module.vpc.public_subnets_cidr_blocks
    private  = module.vpc.private_subnets_cidr_blocks
    database = module.vpc.database_subnets_cidr_blocks
  }
}

output "nat_gateway_ids" {
  value = module.vpc.natgw_ids
}

output "database_route_table_ids" {
  value = module.vpc.database_route_table_ids
}

output "private_route_table_ids" {
  value = module.vpc.private_route_table_ids
}
