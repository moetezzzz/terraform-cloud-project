# Cost estimate (one environment, eu-west-1, on-demand)

Indicative prices; confirm with the AWS Pricing Calculator.

| Resource | Quantity | Approx. per day | Approx. per month |
|---|---|---|---|
| NAT Gateway | 1 | 1.15 USD | 35 USD |
| Application Load Balancer | 1 | 0.54 USD | 16 USD |
| EC2 t3.micro (Auto Scaling) | 2 | 0.50 USD | 15 USD |
| RDS db.t3.micro MySQL, single-AZ | 1 | 0.41 USD | 12 USD |
| Public IPv4 addresses (NAT + ALB) | 3 | 0.36 USD | 11 USD |
| EBS gp3 volumes (servers and RDS storage) | about 36 GB | 0.15 USD | 4 USD |
| Secrets Manager secret | 1 | 0.01 USD | 0.40 USD |
| S3 (state and assets), data transfer | small | under 0.05 USD | variable |
| **Total** | | **about 3.1 USD** | **about 95 USD** |

Billed by the hour: a 3-hour demo costs under 1 USD. The most expensive items are the NAT Gateway, the load balancer and the servers.

Cost controls: t3 instance types enforced by variable validation, one NAT Gateway, single-AZ RDS, budget alert in AWS Budgets, and `terraform destroy` right after each demo. In real production, a NAT Gateway per AZ and Multi-AZ RDS would roughly double the NAT and database lines.
