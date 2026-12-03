# Terraform Cloud Project: highly available web platform on AWS with CI/CD

A modular, secure and reproducible AWS infrastructure written with Terraform, deployed to three environments (dev, test, prod) and validated by a GitHub Actions pipeline.

## Architecture

```
Internet
   |
[Internet Gateway]
   |
[Application Load Balancer]  <- public subnets A/B (10.20.1.0/24, 10.20.2.0/24)
   |  (HTTP 80)
[Auto Scaling Group, 2 to 4 EC2 + nginx]  <- private app subnets A/B (10.20.11.0/24, 10.20.12.0/24)
   |  (MySQL 3306)
[RDS MySQL]  <- private DB subnets A/B (10.20.21.0/24, 10.20.22.0/24)

Private app subnets reach the Internet only through one NAT Gateway.
S3: Terraform state bucket (encrypted, versioned) and an assets bucket (private).
```

Security chain: Internet -> ALB security group -> app security group -> DB security group. Each layer only accepts traffic from the previous one.

## Prerequisites

- An AWS account and an IAM user for the CLI (never use the root account)
- Terraform >= 1.10 (the S3 backend lock file needs it), AWS CLI v2, Git
- A GitHub repository for the pipeline

## Authentication (no secret in Git)

Locally: run `aws configure` (keys are stored in `~/.aws/credentials`, outside the repo) and check with `aws sts get-caller-identity`.

Pipeline: GitHub Actions logs in to AWS with OIDC (temporary credentials). Only two role ARNs are stored as GitHub secrets: `AWS_PLAN_ROLE_ARN` (read-only role used for plans) and `AWS_APPLY_ROLE_ARN` (used only by approved environments).

## Repository layout

```
bootstrap/        S3 state bucket and GitHub OIDC roles (local state, run once)
modules/          network, security, load-balancer, compute, database, storage
environments/     dev, test, prod (each has its own backend key and variables)
docs/             cost estimate, screenshots
.github/workflows/terraform.yml   CI/CD pipeline
```

## Usage

1. Bootstrap (once):
   ```
   cd bootstrap
   terraform init
   terraform apply -var="github_repo=<owner>/<repo>"
   ```
   Then put the bucket name in `environments/*/backend.tf`.
2. Deploy an environment:
   ```
   cd environments/dev
   cp terraform.tfvars.example terraform.tfvars   # optional overrides, no secrets
   terraform init
   terraform plan
   terraform apply
   ```
3. Open the `alb_dns_name` output in a browser (`http://...`).
4. Destroy when finished: `terraform destroy` (state buckets in `bootstrap` are kept).

## Modules

| Module | Purpose |
|---|---|
| network | VPC, 6 subnets over 2 AZ, Internet Gateway, NAT Gateway, route tables |
| security | Security groups (ALB, app, DB), IAM role and instance profile (SSM, no SSH) |
| load-balancer | ALB, listener, target group with health check |
| compute | Launch Template, user_data (nginx), Auto Scaling Group, CPU scaling policy |
| database | RDS MySQL in private subnets, subnet group, parameter group, password in Secrets Manager |
| storage | Private S3 bucket (versioning, encryption, lifecycle), least-privilege IAM policy |

## Main variables

| Variable | Default | Description |
|---|---|---|
| aws_region | eu-west-1 | Region |
| project_name | cloud5 | Naming prefix |
| environment | dev / test / prod | Environment name |
| vpc_cidr | 10.20.0.0/16 | VPC range |
| instance_type | t3.micro | EC2 type |
| min_size / max_size | 2 / 4 (test: 3) | Auto Scaling bounds |
| db_instance_class | db.t3.micro | RDS class |

## Main outputs

`alb_dns_name` (site URL), `db_endpoint` (private DB address), `assets_bucket`.

## CI/CD

- On every Pull Request and push to `main`: `terraform fmt -check`, `init`, `validate` and `plan` run for dev, test and prod. The plan is shown in the run summary and saved as an artifact.
- `apply` never runs automatically. It is started manually (Actions > Run workflow), only from `main`, and test/prod require a reviewer's approval in GitHub Environments.

## Costs and known limits

See `docs/cost-estimate.md`. One environment costs about 3 USD per day, so destroy it after use.
Limits: single NAT Gateway and single-AZ RDS (cost), HTTP only (no domain or certificate for HTTPS), pipeline apply role is broad (to narrow in production).

## Troubleshooting

- `terraform init` fails on the backend: check the bucket name and region in `backend.tf`.
- Targets stay unhealthy: wait 3 to 5 minutes for nginx to install, then check the target group health reason.
- 503 from the ALB: no healthy server yet.
- Pipeline "Not authorized to perform sts:AssumeRoleWithWebIdentity": the trusted `sub` in the role must match the one GitHub sends (it can include numeric owner and repository IDs).
- Push rejected for a large file: `.terraform/` was committed; it must stay in `.gitignore`.
