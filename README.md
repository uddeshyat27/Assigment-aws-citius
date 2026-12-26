# AWS Infrastructure – Citius Assignment

## Project Overview

This project deploys an NGINX web application on AWS using Terraform and GitHub Actions. The infrastructure is deployed across two Availability Zones in the Mumbai region (ap-south-1).

## 1. Deployment Steps

### Prerequisites

- AWS account, AWS CLI, Terraform and Git.
- S3 remote state bucket created using `bootstrap/state-backend/`.
- ACM certificate in the Mumbai region.
- GitHub OIDC provider and IAM deployment role.
- GitHub variables: `AWS_ROLE_ARN`, `AWS_REGION`, `CERTIFICATE_ARN`.
- GitHub secret: `NOTIFICATION_EMAIL`.

### Deploy using GitHub Actions

1. Open the repository and go to Actions.
2. Select **Terraform AWS Infrastructure** and click **Run workflow**.
3. Select the `main` branch and choose `plan` to review the changes.
4. Run the workflow again with `apply` to deploy the infrastructure.
5. Retrieve the application URL from Terraform outputs and test the application.
6. Confirm the SNS email subscription.

### Deploy locally

Configure AWS SSO and set `certificate_arn` and `notification_email` in `terraform/terraform.tfvars`. Do not commit this file.

```powershell
aws sso login --profile citius-sso
$env:AWS_PROFILE = "citius-sso"
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
terraform -chdir=terraform output -raw application_url
```

### Destroy and recreate

Run the GitHub workflow with `destroy` and enter `DESTROY` in the confirmation field. This deletes the application infrastructure and its logs. The S3 backend, ACM certificate, GitHub OIDC configuration and budget are retained. Run `apply` again to recreate the infrastructure.

## 2. Architecture Decisions

| Component | Configuration and reason |
|---|---|
| VPC | 10.0.0.0/16 with two public and two private subnets across two AZs. |
| Internet Gateway | Provides internet connectivity for public subnets. |
| NAT Gateway | One shared NAT Gateway for outbound access from private subnets, to reduce demo costs. |
| Application Load Balancer | Internet-facing ALB distributes traffic to healthy EC2 instances. HTTP redirects to HTTPS. |
| EC2 | Amazon Linux 2023, t3.micro, 10 GB gp3 root volume. NGINX is installed through user data. |
| Terraform | Separate modules for networking, security, IAM, ALB, compute and monitoring. |
| S3 | Remote Terraform state with versioning and state locking. |
| GitHub Actions | Automated plan and manually triggered apply/destroy using OIDC. |
| CloudWatch and SNS | NGINX access/error logs, seven-day retention, high CPU and unhealthy target alarms, email notifications. |

The ALB receives HTTPS requests and forwards HTTP traffic on port 80 to private EC2 instances. A single NAT Gateway reduces cost but creates an outbound connectivity dependency on one AZ.

## 3. Cost Estimate

The estimate uses AWS Pricing Calculator for Mumbai (ap-south-1), with two On-Demand EC2 instances running continuously and assumed traffic and monitoring usage.

| Service | Monthly cost (USD) |
|---|---:|
| EC2 and EBS | $24.20 |
| Application Load Balancer | $23.29 |
| NAT Gateway | $40.94 |
| Public IPv4 | $10.95 |
| CloudWatch | $3.30 |
| S3 | $0.03 |
| SNS | $0.00 |
| Data transfer | $1.09 |
| **Total (calculator summary)** | **$103.80** |

Estimated annual cost: **$1,245.60**, excluding taxes. Upfront cost: $0.

The infrastructure uses one zonal NAT Gateway. Due to calculator configuration restrictions, the estimate uses one Regional NAT Gateway active in one AZ as an approximation. The estimate also does not separately show log ingestion or NAT data processing, and the EBS storage basis and monitoring metric overlap have not been verified. Actual charges may vary with traffic, scaling and monitoring usage.

Detailed calculator export: [My Estimate (1).csv](docs/cost-estimate/My%20Estimate%20%281%29.csv).

Cost optimization: use small EC2 instances, one NAT Gateway, seven-day log retention and an AWS Budget alert. Destroy the demo infrastructure when it is not required.

## 4. Security Measures

- EC2 instances are in private subnets without public IP addresses or inbound SSH access.
- The application security group allows HTTP traffic only from the ALB security group.
- HTTPS is configured using an imported ACM certificate. The self-signed certificate is for demonstration only; production requires a trusted certificate and domain.
- EBS volumes are encrypted and IMDSv2 is required.
- EC2 IAM roles provide access to Systems Manager and CloudWatch.
- GitHub Actions uses OIDC temporary credentials instead of stored AWS access keys.
- S3 remote state is encrypted, versioned and protected against public access.
- Sensitive Terraform variables, credentials and state files are excluded from Git.

## 5. Scaling Strategy

The Auto Scaling Group maintains application capacity across two Availability Zones.

| Setting | Value |
|---|---|
| Minimum capacity | 2 |
| Desired capacity | 2 |
| Maximum capacity | 4 |
| Scaling policy | CPU target tracking at 60% |
| Health checks | EC2 and ALB health checks |

The ASG replaces unhealthy instances automatically. It increases capacity when sustained average CPU utilization exceeds the target and reduces capacity when demand falls, within the configured limits. CloudWatch also monitors high CPU utilization at 80% and unhealthy ALB targets.

## 6. Testing Status

- GitHub Actions OIDC authentication and Terraform plan: successful.
- ASG self-healing by stopping EC2: tested.
- Infrastructure destruction: completed.
- Infrastructure recreation, final monitoring verification and CPU-based scaling: pending final testing.

## 7. Production Improvements

For production, use a NAT Gateway per AZ, a trusted HTTPS certificate, more restrictive deployment IAM permissions and a separate deployment approval step. Additional details are available in `docs/production-readiness.md`.

## Testing and Validation Results

The infrastructure was deployed and tested successfully in the AWS Mumbai region.

| Validation | Result |
|---|---|
| Terraform provisioning | Passed |
| GitHub Actions CI/CD | Passed |
| Infrastructure destroy and recreate | Passed |
| HTTPS application connectivity | Passed |
| HTTP-to-HTTPS redirection | Passed |
| Application load balancing | Passed |
| ASG self-healing | Passed |
| Automatic scale-out (2 to 4 instances) | Passed |
| Automatic scale-in (4 to 2 instances) | Passed |
| CloudWatch log ingestion | Passed |
| CloudWatch alarm and SNS integration | Passed |

### Auto Scaling Test Results

The application infrastructure was tested using controlled CPU load generated through AWS Systems Manager.

The Auto Scaling Group automatically increased capacity from two to four instances and subsequently returned to two instances after the workload decreased.

### Project Deliverables

- [Architecture Diagram](docs/architecture/Citius-Assingment.drawio.pdf)
- [AWS Monthly Cost Estimate](docs/cost-estimate/My%20Estimate%20%281%29.csv)
- [Production Readiness Report](docs/production-readiness/production-readiness.md)
- [Infrastructure Testing Report](docs/testing-report.md)
- [Testing Screenshots](docs/screenshots/)
- [GitHub Actions Workflow](.github/workflows/terraform.yml)

### Estimated Infrastructure Cost

| Billing Period | Estimated Cost |
|---|---|
| Monthly | $103.80 |
| Annually | $1,245.60 |

Actual AWS charges depend on resource usage, scaling activity, data transfer and applicable pricing.

### Production Considerations

The environment uses a self-signed HTTPS certificate and a single NAT Gateway to reduce demonstration costs. These design decisions and recommended production improvements are documented in the production readiness report.