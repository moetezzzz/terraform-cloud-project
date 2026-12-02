# Module load-balancer

Application Load Balancer in the public subnets, HTTP listener and target group with health check.

## Inputs
- name_prefix, vpc_id, public_subnet_ids, alb_sg_id, app_port, health_check_path

## Outputs
- alb_dns_name, target_group_arn

## Example
```hcl
module "load-balancer" {
  source = "../../modules/load-balancer"
  name_prefix       = "cloud5-dev"
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
}
```
