# AWS Infrastructure – Citius Assignment

## Overview
This project deploys a simple, scalable NGINX web application on AWS using Terraform and GitHub Actions. The infrastructure is designed across two Availability Zones in Mumbai (ap-south-1), with private EC2 instances, load balancing, monitoring and automated deployment.

## Architecture
![AWS architecture](docs/architecture/aws-architecture.png)

Users access the application through an internet-facing Application Load Balancer (ALB). HTTP requests redirect to HTTPS, and the ALB forwards requests to NGINX on port 80. EC2 instances run in private subnets and use a NAT Gateway for outbound internet access.

| Component | Configuration |
|---|---|
| VPC | 10.0.0.0/16 |
| Public subnets | 10.0.1.0/24, 10.0.2.0/24 |
| Private subnets | 10.0.11.0/24, 10.0.12.0/24 |
| NAT Gateway | One, shared by both private subnets |
| EC2 | Amazon Linux 2023, t3.micro, 10 GB encrypted gp3 |
| Auto Scaling | Minimum 2, desired 2, maximum 4; CPU target 60% |
| ALB | HTTPS listener, HTTP redirect, target health checks |
| Monitoring | CloudWatch NGINX logs, CPU and unhealthy target alarms, SNS email |

## Repository structure

```text
.github/workflows/terraform.yml  # CI/CD workflow
bootstrap/state-backend/        # S3 backend setup
terraform/                     # Main infrastructure
  modules/                     # Networking, security, IAM, ALB, compute, monitoring
docs/                          # Architecture, cost estimate and readiness report
```

## Prerequisites
- AWS account, AWS CLI, Terraform and Git.
- AWS access through IAM Identity Center (SSO) for local deployment.
- S3 backend created separately using the bootstrap configuration; update backend settings for a different account.
- ACM certificate in ap-south-1 (self-signed for this demo).
- GitHub OIDC provider and deployment IAM role, with trust restricted to this repository and main branch.
- GitHub repository variables: `AWS_ROLE_ARN`, `AWS_REGION`, `CERTIFICATE_ARN`; repository secret: `NOTIFICATION_EMAIL`.

## Deployment
### GitHub Actions
Open Actions → Terraform AWS Infrastructure → Run workflow. Select `main` and choose `plan` to preview changes or `apply` to deploy. Pushes affecting the Terraform configuration or workflow automatically run a plan. GitHub uses OIDC rather than stored AWS access keys.

### Local deployment
From the repository root in PowerShell, authenticate with your configured SSO profile and set the required variables in `terraform/terraform.tfvars` (certificate_arn and notification_email). Do not commit this file.

```powershell
aws sso login --profile citius-sso
$env:AWS_PROFILE = "citius-sso"
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

## Application and security
NGINX is installed automatically through EC2 user data. EC2 has no public IP or inbound SSH access. The application security group permits HTTP from the ALB security group only. IAM instance roles support Systems Manager and CloudWatch. EBS is encrypted and IMDSv2 is required. Terraform state is stored in a versioned, encrypted S3 bucket with public access blocked and S3 lockfile locking.

```powershell
$url = terraform -chdir=terraform output -raw application_url
curl.exe -k $url
```

The `-k` option is for demo testing only because the certificate is self-signed and does not match the ALB hostname.

## Monitoring and scaling
CloudWatch collects NGINX access and error logs with seven-day retention. Alarms monitor high CPU (80%) and unhealthy targets; SNS sends email notifications after subscription confirmation. The ASG replaces unhealthy instances and uses a 60% CPU target tracking policy to adjust capacity.

## Testing status
- GitHub Actions OIDC authentication and plan: successful.
- ASG self-healing after stopping EC2: tested.
- Infrastructure destruction: completed.
- GitHub Actions recreation, final application/monitoring verification and CPU-based scaling demonstration: pending.

## Cost and cleanup
A budget alert is configured. One NAT Gateway and small EC2 instances reduce demo costs. The monthly estimate will be added under `docs/cost-estimate/`.

To remove the application, run the GitHub workflow with `destroy` and enter `DESTROY` in the confirmation field. This removes the application resources and logs. The S3 backend, ACM certificate, GitHub OIDC role/provider and budget are retained for redeployment. Choose `apply` to recreate the application and confirm the new SNS subscription.

## Production improvements
Use a trusted certificate and domain, a NAT Gateway per AZ, tighter deployment IAM permissions, independent deployment approval and additional availability monitoring. See [production readiness report](docs/production-readiness.md).
