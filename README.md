
# AWS WordPress Production and Disaster Recovery using Terraform

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonwebservices)
![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?logo=terraform)
![Linux](https://img.shields.io/badge/Linux-Amazon_Linux_2023-FCC624?logo=linux)
![WordPress](https://img.shields.io/badge/WordPress-CMS-21759B?logo=wordpress)
![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1?logo=mysql)
![GitHub](https://img.shields.io/badge/GitHub-Version_Control-181717?logo=github)

## Project Overview

This project demonstrates the deployment of a WordPress application with separate Production and Disaster Recovery (DR) environments on AWS using Terraform Infrastructure as Code (IaC).

The infrastructure is provisioned using reusable Terraform modules. Automated Bash scripts and cron jobs synchronize WordPress application files, media assets, and MySQL database backups between Production and DR environments through Amazon S3.

The project focuses on infrastructure automation, cloud security, disaster recovery, troubleshooting, and cost optimization.

## Project Objectives

- Automate AWS infrastructure provisioning using Terraform.
- Implement separate Production and Disaster Recovery environments.
- Configure secure HTTPS access using ACM and Route 53.
- Automate application files and database backup synchronization.
- Implement and test manual disaster recovery and failback.
- Follow IAM least-privilege security principles.
- Manage infrastructure source code using Git and GitHub.
- Minimize AWS costs through controlled resource cleanup.

## Architecture Diagram

```mermaid
flowchart TD
    U[Users / Browser] --> DNS[Amazon Route 53]
    ACM[AWS Certificate Manager] -. TLS .-> PALB
    ACM -. TLS .-> DALB

    DNS --> PALB
    DNS --> DALB

    subgraph VPC["AWS VPC - ap-south-1"]
        subgraph PUBLIC["Public Subnets"]
            PALB[Production ALB]
            DALB[DR ALB]
            PEC2[Production EC2 - WordPress]
            DEC2[DR EC2 - WordPress]

            PALB --> PEC2
            DALB --> DEC2
        end

        subgraph PRIVATE["Private Database Subnets"]
            PRDS[(Production RDS MySQL)]
            DRDS[(DR RDS MySQL)]
        end

        PEC2 --> PRDS
        DEC2 --> DRDS
    end

    PEC2 -->|File Synchronization| S3M[Amazon S3 - Media Bucket]
    PEC2 -->|Code and Database Backups| S3B[Amazon S3 - Backup Bucket]

    S3M -->|Media Restore| DEC2
    S3B -->|Code and Database Restore| DEC2

    IAM[AWS IAM Roles] -. Permissions .-> PEC2
    IAM -. Permissions .-> DEC2

    SM[AWS Secrets Manager] -. Database Credentials .-> PEC2
    SM -. Database Credentials .-> DEC2
```

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Amazon Linux 2023 | Operating system |
| Apache HTTP Server | Web server |
| PHP | WordPress application runtime |
| WordPress | Content management system |
| MySQL | Relational database |
| Bash Scripting | Automation |
| Cron | Scheduled synchronization |
| AWS CLI | AWS resource operations |
| Git and GitHub | Version control |

## AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Isolated cloud networking |
| Amazon EC2 | Production and DR application servers |
| Amazon RDS | Production and DR MySQL databases |
| Amazon S3 | Application files, media and database backups |
| Application Load Balancer | HTTP/HTTPS traffic management |
| Amazon Route 53 | DNS and domain management |
| AWS Certificate Manager | SSL/TLS certificates |
| AWS IAM | Role-based resource permissions |
| AWS Secrets Manager | Database credential management |
| AWS Systems Manager | Secure instance administration |

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| AWS Region | ap-south-1 (Mumbai) |
| VPC CIDR | 10.0.0.0/16 |
| Availability Zones | ap-south-1a, ap-south-1b |
| Production Public Subnet | 10.0.1.0/24 |
| DR Public Subnet | 10.0.2.0/24 |
| Production Private Subnet | 10.0.11.0/24 |
| DR Private Subnet | 10.0.12.0/24 |
| EC2 Instance Type | t3.micro |
| RDS Instance Class | db.t4g.micro |
| Database Engine | MySQL 8.4 |
| Database Port | 3306 |
| Application Port | 80 |
| HTTPS Port | 443 |
| Synchronization Schedule | Every 2 minutes |
| Production Domain | deepaksannasi.shop |
| DR Domain | dr.deepaksannasi.shop |

## Repository Structure

```text
aws-wordpress-prod-dr-terraform/
│
├── main.tf
├── provider.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── terraform.tfvars.example
├── .terraform.lock.hcl
├── .gitignore
├── README.md
│
├── modules/
│   ├── vpc/
│   ├── security-group/
│   ├── ec2/
│   ├── rds/
│   ├── alb/
│   ├── s3/
│   ├── iam/
│   ├── acm/
│   ├── route53/
│   └── route53-records/
│
├── scripts/
│   ├── wordpress-install.sh.tftpl
│   ├── file-sync-common.sh
│   ├── prod-file-sync.sh
│   ├── dr-file-sync.sh
│   ├── db-sync-common.sh
│   ├── db-backup.sh
│   ├── db-restore.sh
│   └── setup-cron.sh
│
└── docs/
    ├── architecture.md
    ├── deployment.md
    ├── disaster-recovery.md
    ├── troubleshooting.md
    └── screenshots/
```

## Terraform Modules

The project uses 10 reusable Terraform modules.

| Module | Description |
|---|---|
| vpc | Creates VPC, subnets, route tables and Internet Gateway |
| security-group | Configures network access rules |
| ec2 | Provisions Production and DR WordPress servers |
| rds | Creates separate MySQL databases |
| alb | Creates load balancers, listeners and target groups |
| s3 | Creates media and backup buckets |
| iam | Creates IAM roles, policies and instance profiles |
| acm | Requests and validates SSL/TLS certificates |
| route53 | Creates the DNS hosted zone |
| route53-records | Maps application domains to load balancers |

## Application Request Flow

```text
User
  |
  v
Amazon Route 53
  |
  v
Application Load Balancer (HTTPS)
  |
  v
EC2 - Apache + PHP + WordPress
  |
  v
Amazon RDS MySQL
```

1. The user accesses the WordPress domain.
2. Route 53 resolves the domain to the corresponding ALB.
3. The ALB terminates HTTPS using an ACM certificate.
4. The ALB forwards HTTP requests to the WordPress EC2 instance.
5. WordPress processes the request and communicates with RDS.
6. The application returns the response to the user.

## Backup and Synchronization Workflow

### Application and Media Synchronization

```text
Production EC2
      |
      | AWS S3 Sync
      v
Amazon S3 Buckets
      |
      | AWS S3 Sync
      v
Disaster Recovery EC2
```

- Production uploads WordPress application files and media assets to S3.
- DR downloads the corresponding files from S3.
- Synchronization is automated using Bash scripts and cron jobs.
- Environment-specific configuration files such as wp-config.php are excluded.
- File integrity is verified using SHA-256 checksums.

### Database Backup and Restore

```text
Production RDS
      |
      | mysqldump
      v
Compressed SQL Backup
      |
      | SHA-256 Verification
      v
Amazon S3 Backup Bucket
      |
      | Download and Validate
      v
DR EC2 Restore Script
      |
      v
Disaster Recovery RDS
```

The database synchronization process includes:

- Logical MySQL database backups using mysqldump.
- Gzip compression to reduce backup storage.
- SHA-256 checksum generation.
- Backup manifest creation.
- Uploading backups to Amazon S3.
- Downloading and validating backups in DR.
- Restoring verified backups into the DR database.
- Preventing duplicate restores using backup identifiers.
- Preventing overlapping jobs using flock.
- Recording backup and restore operations in log files.

## Cron Job Automation

| Task | Schedule |
|---|---|
| Production file synchronization | Every 2 minutes |
| DR file synchronization | Every 2 minutes |
| Production database backup | Every 2 minutes |
| DR database restore | Every 2 minutes, offset by one minute |

Example cron expressions:

```bash
# File synchronization and Production database backup
*/2 * * * *

# DR database restore
1-59/2 * * * *
```

The two-minute schedule represents the configured synchronization frequency, not a guaranteed Recovery Point Objective (RPO).

## Security Implementation

- IAM roles instead of hardcoded AWS access keys on application instances.
- Separate IAM permissions for Production and DR.
- Production write access and DR read access to required S3 prefixes.
- Private RDS database subnets.
- Security-group-based communication between AWS resources.
- HTTPS encryption using ACM certificates.
- Encrypted RDS storage and EC2 root volumes.
- TLS-enabled database connections.
- AWS Secrets Manager for database credentials.
- S3 server-side encryption.
- S3 versioning and lifecycle policies.
- S3 Block Public Access.
- IMDSv2 enforcement on application EC2 instances.
- Secure Terraform state and credential handling.
- AWS Systems Manager access without public SSH on application instances.

## Disaster Recovery Strategy

This project implements a same-region, warm-standby-style disaster recovery architecture across two Availability Zones.

During normal operation:

- Production serves application traffic.
- DR infrastructure remains available in standby mode.
- Application files and database backups are synchronized periodically.
- Public access to the DR application is restricted until promotion.
- The DR health-check endpoint remains available.

### Disaster Recovery Testing

The recovery test was performed using the following procedure:

1. Verify the latest Production backup and DR restore.
2. Pause scheduled synchronization jobs.
3. Simulate a Production application failure.
4. Stop the Production Apache and PHP-FPM services.
5. Verify that the DR environment is available.
6. Remove the DR standby access restriction.
7. Promote the DR application.
8. Access WordPress through the DR domain.
9. Verify synchronized posts and media files.
10. Restore Production services.
11. Return DR to standby mode.
12. Resume and verify automated synchronization.

### Observed Recovery Results

| Metric | Result |
|---|---|
| Observed recovery duration | 6 minutes 38 seconds |
| Recovery point age during test | 5 minutes 25 seconds |
| Synchronization schedule | Every 2 minutes |
| Observed final backup-to-restore duration | 63 seconds |
| File integrity verification | Successful |
| Database restore verification | Successful |
| Manual DR promotion | Successful |
| Failback and synchronization resumption | Successful |

These measurements are specific to the controlled lab test. They are not guaranteed production RTO or RPO values.

## Deployment Instructions

### Prerequisites

- AWS account
- Terraform installed
- AWS CLI installed
- Git installed
- Appropriate AWS IAM permissions
- Registered domain name

### Step 1: Clone the Repository

```bash
git clone https://github.com/Deepaksannasi/aws-wordpress-prod-dr-terraform.git

cd aws-wordpress-prod-dr-terraform
```

### Step 2: Configure AWS Authentication

Configure an authorized AWS identity using temporary credentials or an IAM role where possible.

Verify the identity:

```bash
aws sts get-caller-identity
```

### Step 3: Configure Terraform Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Update the variables according to your AWS environment and domain.

```bash
vi terraform.tfvars
```

Before deployment, review and restore any resource protection settings modified during the lab cleanup.

### Step 4: Initialize Terraform

```bash
terraform init
```

### Step 5: Format and Validate

```bash
terraform fmt -recursive

terraform validate
```

### Step 6: Review the Execution Plan

```bash
terraform plan -out=deployment.tfplan
```

Review all resource additions, changes, replacements and deletions.

### Step 7: Deploy Infrastructure

```bash
terraform apply deployment.tfplan
```

For a fresh domain deployment, Route 53 hosted zone creation and registrar nameserver configuration may need to be completed separately before ACM validation can succeed.

### Step 8: Verify Terraform Outputs

```bash
terraform output
```

### Step 9: Verify Application Services

Run the following commands on the application EC2 instances:

```bash
systemctl status httpd

systemctl status php-fpm

systemctl status crond

curl -I http://localhost/healthy.html
```

### Step 10: Verify Synchronization

```bash
ls -lh /var/log/wordpress-sync/

tail -n 50 /var/log/wordpress-sync/*.log
```

Enable synchronization only after WordPress installation, database initialization and standby configuration have been verified.

## Real-Time Troubleshooting

| Issue | Resolution |
|---|---|
| Amazon Linux package installation failure | Updated bootstrap commands for Amazon Linux 2023 |
| Apache service unavailable | Verified package installation and cloud-init logs |
| ALB target health failure | Checked health endpoint, service status and security groups |
| WordPress database connection failure | Verified RDS endpoint, credentials and network connectivity |
| Terraform templatefile parsing error | Escaped Apache rewrite expressions in the Terraform template |
| MySQL backup command failure | Removed an unsupported connect-timeout option from the shared client configuration |
| S3 Access Denied | Verified IAM permissions and object prefixes |
| DR content synchronization issues | Verified file synchronization and database restore operations |
| SSH public-key authentication failure | Corrected authorized_keys configuration and key permissions |
| SCP backup transfer failure | Configured matching SSH keys and verified transferred file integrity |
| Git remote configuration failure | Configured the GitHub remote repository |
| Terraform cleanup protection | Reviewed and explicitly modified resource deletion-protection settings |

## Useful Troubleshooting Commands

```bash
# Verify AWS identity
aws sts get-caller-identity

# Check Apache status
systemctl status httpd

# Check PHP-FPM status
systemctl status php-fpm

# Check cron service
systemctl status crond

# Check application health
curl -I http://localhost/healthy.html

# Check listening ports
ss -lntp

# Check EC2 user-data logs
tail -n 100 /var/log/cloud-init-output.log

# Check Apache error logs
tail -n 100 /var/log/httpd/error_log

# Check synchronization logs
ls -lh /var/log/wordpress-sync/

# Verify Terraform configuration
terraform validate

# Check Terraform-managed resources
terraform state list

# Verify backup integrity
sha256sum <backup-file>

# Verify compressed backup
gzip -t <backup-file>
```

## Cost Optimization

- Used small EC2 and RDS instance classes for lab implementation.
- Avoided NAT Gateway costs in the lab architecture.
- Used Single-AZ RDS instances for each environment.
- Configured S3 lifecycle policies.
- Compressed database backups before uploading to S3.
- Destroyed Terraform-managed infrastructure after project testing.
- Preserved application backups and Terraform source code before cleanup.

## Infrastructure Cleanup

The project infrastructure was destroyed using Terraform after completing deployment, synchronization and disaster recovery testing.

Before destruction:

- Application files and media were backed up.
- MySQL database backups were exported.
- Backup integrity was verified.
- Terraform state was backed up securely.
- Project source code was pushed to GitHub.
- Resource deletion plans were reviewed.

For an intentional cleanup:

```bash
terraform plan -destroy -out=cleanup.tfplan
```

Review the plan carefully before executing:

```bash
terraform apply cleanup.tfplan
```

Verify the remaining Terraform-managed resources:

```bash
terraform state list
```

Deletion protection must only be disabled intentionally after verifying backups and understanding the impact.

Resources created outside Terraform must be checked separately.

## Project Achievements

- Implemented 10 reusable Terraform modules.
- Provisioned 75 Terraform-managed infrastructure resources.
- Automated WordPress installation using EC2 user data.
- Configured secure Production and DR environments.
- Implemented automated file and database synchronization.
- Successfully performed a controlled manual DR recovery test.
- Verified backup integrity using SHA-256 checksums.
- Tested failback and synchronization resumption.
- Managed infrastructure source code using GitHub.
- Completed Terraform-managed infrastructure cleanup.

## Project Limitations

- Production and DR are deployed within the same AWS region.
- The architecture does not protect against a complete regional outage.
- DR promotion is manual rather than automatic DNS failover.
- Each environment uses a single application EC2 instance.
- RDS instances use Single-AZ deployment.
- Scheduled database backups are not continuous database replication.
- A static ALB health endpoint does not verify database health.
- Full restoration from the exported offline archive was not tested.
- The application infrastructure is no longer running after cleanup.

## Future Enhancements

- Implement cross-region disaster recovery.
- Configure Route 53 failover routing.
- Implement EC2 Auto Scaling.
- Enable RDS Multi-AZ deployment.
- Implement automated infrastructure CI/CD.
- Configure Terraform remote state with Amazon S3 and state locking.
- Implement CloudWatch monitoring and SNS notifications.
- Integrate Prometheus and Grafana monitoring.
- Implement automated backup recovery testing.
- Improve application-level health checks.
- Move application servers into private subnets with appropriate outbound connectivity.

## Key Learning Outcomes

Through this project, I gained practical experience in:

- AWS cloud infrastructure deployment.
- Terraform Infrastructure as Code.
- Modular Terraform architecture.
- Linux administration and Bash scripting.
- AWS networking and security.
- WordPress application deployment.
- Database backup and recovery.
- Disaster recovery implementation.
- Infrastructure troubleshooting.
- Git and GitHub version control.
- Cloud resource lifecycle and cost management.

## Author

**Deepakkumar S**

MCA Graduate | Aspiring AWS Cloud Engineer and DevOps Engineer

- GitHub: [Deepaksannasi](https://github.com/Deepaksannasi)
- LinkedIn: [Deepakkumar S](https://www.linkedin.com/in/deepaksannasi/)

---

This project was implemented for hands-on learning and practical experience in AWS Cloud Computing, Terraform, DevOps automation and Disaster Recovery.
