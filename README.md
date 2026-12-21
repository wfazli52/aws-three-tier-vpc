# Three-tier AWS network

A network for a web application across two availability zones, with public, private and database subnets.

```mermaid
graph LR
  I[Internet] -->|443| W[Web tier] -->|8080| A[App tier] -->|5432| D[Database tier]
  A -->|updates only| N[NAT gateway] --> I
```

Each tier accepts traffic only from the one before it, and the database has no route to the internet.

## Test it

```powershell
terraform init
```
```powershell
terraform test
```

## Building it for real

The tests need no AWS account and cost nothing. `terraform apply` creates real resources and **costs about $1.20 a day, or twice that with `high_availability = true`**, plus traffic (approximate US prices, December 2026, so check AWS pricing first). Set a billing alert, and run `terraform destroy` the same day.

**Not done yet:** this has only been tested against simulated AWS, never deployed to a real account.

## Learn it

[LESSON.md](LESSON.md) explains how it works, with exercises and interview questions.

## Credits

[terraform-aws-vpc](https://github.com/terraform-aws-modules/terraform-aws-vpc) (Apache-2.0) builds the VPC, subnets and gateways. The address plan, security groups and tests are this project's own.

Built with AI assistance.
