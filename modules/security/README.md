# Module security

Security groups (ALB, app, DB) chained by security group references, and the IAM role and instance profile of the servers (SSM only, no SSH).

## Inputs
- name_prefix, vpc_id, app_port (default 80), db_port (default 3306)

## Outputs
- alb_sg_id, app_sg_id, db_sg_id, instance_profile_name, app_role_name

## Example
```hcl
module "security" {
  source = "../../modules/security"
  name_prefix = "cloud5-dev"
  vpc_id      = module.network.vpc_id
}
```
