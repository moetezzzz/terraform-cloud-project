# Module network

VPC, 2 public, 2 private app and 2 private DB subnets over 2 AZ, Internet Gateway, one NAT Gateway and route tables.

## Inputs
- name_prefix, vpc_cidr, azs, public_subnet_cidrs, private_app_subnet_cidrs, private_db_subnet_cidrs

## Outputs
- vpc_id, vpc_cidr, public_subnet_ids, private_app_subnet_ids, private_db_subnet_ids

## Example
```hcl
module "network" {
  source = "../../modules/network"
  name_prefix = "cloud5-dev"
  vpc_cidr    = "10.20.0.0/16"
  azs         = ["eu-west-1a", "eu-west-1b"]
  public_subnet_cidrs      = ["10.20.1.0/24", "10.20.2.0/24"]
  private_app_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
  private_db_subnet_cidrs  = ["10.20.21.0/24", "10.20.22.0/24"]
}
```
