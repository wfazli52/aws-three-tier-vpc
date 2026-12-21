# Lesson: Three-tier AWS network

## The problem

If a web server and a database sit in one open network, breaking into the first gives you the second. Layers make an attacker beat each one separately.

## How it works

- **VPC**: your private network in AWS, `10.20.0.0/16` here.
- **Availability zone**: a separate data center location. Using two means one can fail.
- **Public subnet**: has a route to an internet gateway.
- **Private subnet**: goes out through a NAT gateway, and nothing can start a connection in.
- **Database subnet**: no internet route at all.
- **Security group**: a stateful firewall around a server. The database rule allows the app's *group*, not an address, so it keeps working as servers come and go.

## Break it on purpose

1. In `main.tf`, delete `create_database_subnet_route_table = true` and run `terraform test`. The database test fails, because the database would share the route to the internet.
2. In `db_from_app`, allow the web group instead of the app group. The tier test fails.

## Interview questions

**Security group or network ACL?** A security group is stateful and protects a server. A network ACL is stateless and protects a subnet, so replies need their own rule.

**One NAT gateway or two?** One is cheaper. But if its zone fails, private servers in the other zone lose internet too.

**What makes a subnet public?** Its route to an internet gateway, not its name.
