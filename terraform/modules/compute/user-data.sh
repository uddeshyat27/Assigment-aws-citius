#!/bin/bash
set -e

dnf install -y nginx

systemctl enable nginx
systemctl start nginx

systemctl enable --now amazon-ssm-agent

HOSTNAME=$(hostname)

cat > /usr/share/nginx/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Citius AWS Application</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6f8;
            text-align: center;
            padding: 80px;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 12px;
            max-width: 700px;
            margin: auto;
        }
        h1 { color: #232f3e; }
        h2 { color: #16803c; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Citius AWS Assignment</h1>
        <h2>Application is running successfully</h2>
        <p>Deployed using Terraform</p>
        <p>Application Load Balancer and Auto Scaling</p>
        <p>Server: $HOSTNAME</p>
        <p>Region: Mumbai (ap-south-1)</p>
        <p>Environment: Production Demo</p>
    </div>
</body>
</html>
EOF

# Install CloudWatch agent
dnf install -y amazon-cloudwatch-agent

# Configure CloudWatch log collection
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'CWEOF'
{
  "agent": {
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/nginx/access.log",
            "log_group_name": "/citius-prod/nginx/access",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/nginx/error.log",
            "log_group_name": "/citius-prod/nginx/error",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  }
}
CWEOF

# Start CloudWatch agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

systemctl enable amazon-cloudwatch-agent