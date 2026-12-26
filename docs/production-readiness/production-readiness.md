# Production Readiness Report

**Project:** Citius AWS Infrastructure Assignment  
**Region:** Asia Pacific (Mumbai) – ap-south-1

## Current Implementation

| Area | Implementation |
|---|---|
| Availability | Application Load Balancer and EC2 Auto Scaling across two Availability Zones. |
| Networking | Two public and two private subnets, with one NAT Gateway for outbound connectivity. |
| Security | Private EC2 instances, restricted security groups, IAM roles, encrypted EBS, IMDSv2 and HTTPS. |
| Scaling | Minimum 2, desired 2 and maximum 4 instances, with a 60% average CPU target. |
| Monitoring | CloudWatch application logs, CPU and unhealthy target alarms, and SNS email notifications. |
| Deployment | Modular Terraform, S3 remote state with locking, and GitHub Actions using OIDC authentication. |
| Cost management | On-Demand t3.micro instances, one NAT Gateway, seven-day log retention and an AWS Budget alert. |

## Testing Status

- GitHub Actions authentication and Terraform plan: successful.
- Auto Scaling instance replacement: tested successfully.
- Infrastructure destruction: completed.
- Infrastructure recreation, final application and monitoring verification, and CPU-based scaling: pending final testing.

## Recommended Production Improvements

- Deploy a NAT Gateway in each Availability Zone to remove the single-AZ outbound dependency.
- Use a registered domain and a publicly trusted ACM certificate instead of the self-signed demonstration certificate.
- Further restrict GitHub deployment IAM permissions and introduce independent deployment approvals.
- Validate scaling under load, alarm notifications and application availability before go-live.
- Define backup, disaster recovery and log retention requirements based on business needs.

## Conclusion

The infrastructure demonstrates a repeatable, secure-by-design, multi-AZ application deployment. It is suitable for an assignment demonstration. The pending tests and recommended improvements should be completed before using it for a live production workload.
