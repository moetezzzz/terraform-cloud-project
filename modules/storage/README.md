# Module storage

Private S3 bucket (public access blocked, versioning, encryption, lifecycle rule) and a least-privilege IAM policy for the servers.

## Inputs
- name_prefix, app_role_name, noncurrent_version_days

## Outputs
- bucket_name, bucket_arn

## Example
```hcl
module "storage" {
  source = "../../modules/storage"
  name_prefix   = "cloud5-dev"
  app_role_name = module.security.app_role_name
}
```
