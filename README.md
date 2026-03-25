# Production-Ready Multi-Tier AWS Infrastructure

Enterprise-level multi-tier AWS infrastructure using **Terraform** (with Remote S3 Backend) and **Ansible** for automated configuration management.

## Architecture

```
                    ┌─────────────────────────┐
                    │       Internet           │
                    └────────────┬─────────────┘
                                 │
                    ┌────────────▼─────────────┐
                    │    Internet Gateway       │
                    └────────────┬─────────────┘
                                 │
              ┌──────────────────┼──────────────────┐
              │                  │                   │
    ┌─────────▼────────┐  ┌─────▼──────────┐  ┌─────▼──────────┐
    │  Public Subnet   │  │ Public Subnet  │  │   NAT Gateway  │
    │   (us-east-1a)   │  │  (us-east-1b)  │  │                │
    └─────────┬────────┘  └─────┬──────────┘  └────────┬───────┘
              │                 │                       │
    ┌─────────▼─────────────────▼──────────┐           │
    │      Application Load Balancer       │           │
    └─────────┬─────────────────┬──────────┘           │
              │                 │                       │
    ┌─────────▼────────┐  ┌────▼───────────┐           │
    │ Private Subnet   │  │ Private Subnet │◄──────────┘
    │  (us-east-1a)    │  │  (us-east-1b)  │
    │  ┌────────────┐  │  │  ┌────────────┐│
    │  │ EC2 (ASG)  │  │  │  │ EC2 (ASG)  ││
    │  └────────────┘  │  │  └────────────┘│
    └──────────────────┘  └────────────────┘
```

## Technologies

| Tool | Purpose |
|------|---------|
| Terraform | Infrastructure provisioning (IaC) |
| S3 | Remote state storage |
| DynamoDB | State locking |
| VPC / Subnets | Network isolation |
| ALB | Load balancing across AZs |
| Auto Scaling | High availability & scalability |
| Security Groups + NACLs | Multi-layer security |
| Ansible | Server configuration management |

## Project Structure

```
├── main.tf                    # Root module — wires all modules
├── variables.tf               # Input variables
├── outputs.tf                 # Output values
├── backend.tf                 # S3 remote backend config
├── terraform.tfvars           # Variable values
├── modules/
│   ├── vpc/                   # VPC, subnets, IGW, NAT GW, route tables
│   ├── security_groups/       # ALB SG, App SG, DB SG, NACLs
│   ├── alb/                   # Application Load Balancer
│   └── autoscaling/           # Launch template + Auto Scaling Group
├── ansible/
│   ├── ansible.cfg            # Ansible configuration
│   ├── inventory/
│   │   └── aws_ec2.yml        # Dynamic EC2 inventory
│   ├── playbooks/
│   │   ├── site.yml           # Main playbook
│   │   ├── webserver.yml      # Web server configuration
│   │   └── database.yml       # Database placeholder
│   └── roles/
│       ├── common/            # Base system config
│       ├── nginx/             # Nginx install + config
│       └── app/               # Application deployment
└── README.md
```

## Prerequisites

- AWS Account with IAM user (Admin permissions)
- Terraform v1.5+
- Ansible installed
- AWS CLI configured (`aws configure`)
- Git installed

## Quick Start

### 1. Create Remote Backend (one-time setup)

```bash
# Create S3 bucket for state
aws s3api create-bucket --bucket my-terraform-state-bucket-12345 --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning --bucket my-terraform-state-bucket-12345 \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for locking
aws dynamodb create-table --table-name terraform-lock-table \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST --region us-east-1
```

### 2. Deploy Infrastructure

```bash
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### 3. Configure Servers with Ansible

```bash
cd ansible
ansible all -i inventory/aws_ec2.yml -m ping
ansible-playbook -i inventory/aws_ec2.yml playbooks/site.yml
```

### 4. Verify

```bash
terraform output alb_dns_name
curl http://<alb-dns-name>
```

### 5. Cleanup

```bash
terraform destroy
```

## Key Design Decisions

- **Modular Architecture**: Each infrastructure layer is a separate Terraform module for reusability
- **Multi-AZ Deployment**: Resources span two AZs for high availability
- **Private Compute**: EC2 instances run in private subnets with internet access via NAT Gateway
- **Defense in Depth**: Both Security Groups (instance-level) and NACLs (subnet-level) for security
- **Remote State**: S3 backend with DynamoDB locking enables safe team collaboration
- **Dynamic Inventory**: Ansible discovers EC2 instances by tags instead of static IPs
