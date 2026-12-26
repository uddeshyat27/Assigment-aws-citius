# Infrastructure Testing and Validation Report

## 1. Project Overview

- **Project:** Citius AWS Infrastructure Assignment
- **Engineer:** Uddeshya Tiwari
- **AWS Region:** Mumbai (ap-south-1)
- **Environment:** Production Demo
- **Testing Date:** 26 December 2026
- **Infrastructure Provisioning:** Terraform
- **CI/CD:** GitHub Actions

## 2. Testing Summary

| Test Case | Validation | Result |
|---|---|---|
| Infrastructure provisioning | Terraform deployment | PASS |
| Remote state | S3 backend and state retrieval | PASS |
| CI/CD authentication | GitHub Actions OIDC | PASS |
| Infrastructure destruction | Terraform destroy | PASS |
| Infrastructure recreation | Terraform apply | PASS |
| Application connectivity | HTTPS HTTP 200 response | PASS |
| HTTP redirection | HTTP 301 redirect to HTTPS | PASS |
| Load balancing | Responses from multiple EC2 instances | PASS |
| Target group health | Healthy application targets | PASS |
| ASG self-healing | Automatic unhealthy instance replacement | PASS |
| Automatic scale-out | Capacity increased from 2 to 4 | PASS |
| Automatic scale-in | Capacity decreased from 4 to 2 | PASS |
| CloudWatch log ingestion | NGINX access log collection | PASS |
| CloudWatch monitoring | Alarm configuration and notification testing | PASS |
| SNS notifications | Email notification delivery | PASS |
| AWS Budget | Budget and alert configuration | Configured |

## 3. Application Validation

The application was deployed on private EC2 instances running NGINX and accessed through an internet-facing Application Load Balancer.

The following behavior was validated:

- HTTPS application requests returned HTTP 200 OK.
- HTTP requests returned HTTP 301 redirects to HTTPS.
- Requests were successfully served by multiple backend instances.
- Backend EC2 instances were not directly exposed to the internet.

HTTPS testing was performed using a self-signed certificate. Certificate verification was bypassed during controlled application connectivity tests.

## 4. Auto Scaling Validation

### Configuration

| Parameter | Value |
|---|---|
| Minimum capacity | 2 |
| Initial desired capacity | 2 |
| Maximum capacity | 4 |
| Scaling policy | CPU-based target tracking |
| Target CPU utilization | 60% |
| Instance warm-up | 300 seconds |

### Testing Method

AWS Systems Manager Run Command was used to generate controlled CPU load on private EC2 instances without opening SSH access.

During testing, CPU credit mode was temporarily changed to Unlimited to support sustained CPU utilization on burstable instances.

### Actual Scaling Results

All timestamps are in IST.

| Time | Activity | Capacity |
|---|---|---|
| 19:22:11 | Initial deployment | 0 to 2 |
| 20:00:08 | Unhealthy instance termination | Replacement initiated |
| 20:00:09 | Replacement instance launched | 2 maintained |
| 20:27:49 | CloudWatch AlarmHigh triggered | 2 to 4 |
| 20:49:51 | CloudWatch AlarmLow triggered | 4 to 3 |
| 20:51:07 | CloudWatch AlarmLow triggered | 3 to 2 |

All recorded scaling activities completed successfully.

### Conclusion

The Auto Scaling Group successfully demonstrated automatic instance replacement, workload-based scale-out and automatic scale-in without manually changing the desired capacity.

## 5. Monitoring and Alerting

CloudWatch was configured to collect NGINX application logs and monitor infrastructure health.

The following monitoring capabilities were validated:

- NGINX access log ingestion.
- CPU utilization monitoring.
- ALB unhealthy target monitoring configuration.
- CloudWatch target tracking alarms.
- Custom alarm notification integration.
- SNS email notification delivery.

Custom notification testing was performed separately from automatic scaling validation.

## 6. Security Validation

The infrastructure incorporates the following security controls:

- EC2 instances deployed in private subnets.
- No public IP addresses assigned to application instances.
- No inbound SSH access.
- Application traffic restricted to the ALB security group.
- IAM roles used for EC2 access.
- GitHub Actions authenticated using OIDC.
- Encrypted EBS root volumes.
- IMDSv2 enforced.
- S3 public access blocked.
- Encrypted and versioned Terraform remote state.
- HTTPS listener with HTTP-to-HTTPS redirection.

## 7. Known Limitations

- A self-signed certificate is used for demonstration purposes. Production deployment requires a trusted certificate and custom domain.
- A single NAT Gateway is used to reduce demonstration costs. Production environments should consider one NAT Gateway per Availability Zone.
- Burstable EC2 instances are used for cost optimization. Sustained production workloads require appropriate instance sizing.
- GitHub Actions deployment permissions should be further restricted for a production environment.
- Production deployments should include protected environments and independent approval controls.

## 8. Testing Evidence

Supporting screenshots are available in the [screenshots directory](screenshots/).

## 9. Final Conclusion

The infrastructure successfully demonstrated automated provisioning, application availability, load balancing, self-healing, automatic scaling, centralized monitoring and notification integration.

The deployment meets the tested functional requirements of the assignment, with production-specific improvements documented separately.