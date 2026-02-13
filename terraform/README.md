# Mattermost on AWS — Terraform

Deploy a production-ready Mattermost server on AWS with a single `terraform apply`.

## Architecture

- **EC2** (t3.medium) running official Mattermost Docker image
- **RDS PostgreSQL 16** — encrypted, automated backups
- **S3** — file storage via IAM instance profile (no access keys)
- **ALB** — TLS termination; works immediately over HTTP without a domain
- **NAT Gateway** — outbound internet for the private EC2 instance
- **SSM Session Manager** — shell access without SSH keys

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- AWS CLI configured with credentials (`aws configure`)
- Sufficient IAM permissions (VPC, EC2, RDS, S3, ALB, IAM, ACM, Route 53)

## Quick Start

```bash
cd terraform

# 1. Configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — set db_password at minimum

# 2. Deploy
terraform init
terraform plan
terraform apply

# 3. Wait ~5 minutes, then visit the mattermost_url output
# 4. Register your first user (becomes admin)
```

## Shell Access (SSM)

```bash
aws ssm start-session --target $(terraform output -raw ec2_instance_id)

# View setup log
cat /var/log/mattermost-setup.log

# View container logs
docker logs mattermost
```

## Custom Domain with HTTPS

Set both variables in `terraform.tfvars`:

```hcl
domain_name     = "chat.example.com"
route53_zone_id = "Z0123456789ABCDEFGHIJ"
```

This will:
- Create an ACM certificate with DNS validation
- Add a Route 53 alias record pointing to the ALB
- Enable the HTTPS listener with TLS 1.3
- Redirect HTTP to HTTPS

## Estimated Monthly Cost

| Resource | Approximate Cost |
|----------|-----------------|
| EC2 t3.medium | $30 |
| RDS db.t3.small | $30 |
| NAT Gateway | $32 |
| ALB | $18 |
| S3 | ~$3 |
| Elastic IP | $4 |
| **Total** | **~$117/month** |

## Destroy

```bash
terraform destroy
```

All resources including the S3 bucket (force_destroy enabled) and RDS (skip_final_snapshot) will be removed.
