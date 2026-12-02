# Module compute

Launch Template (Amazon Linux 2023, nginx via user_data, IMDSv2, encrypted disk), Auto Scaling Group over the private app subnets and a CPU target-tracking policy.

## Inputs
- name_prefix, private_app_subnet_ids, app_sg_id, instance_profile_name, target_group_arn, instance_type, min_size, max_size

## Outputs
- asg_name

## Example
```hcl
module "compute" {
  source = "../../modules/compute"
  name_prefix            = "cloud5-dev"
  private_app_subnet_ids = module.network.private_app_subnet_ids
  app_sg_id              = module.security.app_sg_id
  instance_profile_name  = module.security.instance_profile_name
  target_group_arn       = module.load_balancer.target_group_arn
}
```
