# Northstar Goods — 3-Tier AWS Cloud Migration (Terraform + Docker + CI/CD)

A reproducible, \$0.00 AWS Free-Tier 3-tier web application migrated to AWS using modular **Terraform**, **Docker**, **Amazon ECR**, and **GitHub Actions** with automated security scanning (`tfsec`) and manual approval gates.

---

## Architecture Overview

```text
                                Internet
                                   │
                                   ▼
   ┌───────────────────────────────────────────────────────────────┐
   │  VPC (10.0.0.0/16) — 2 Availability Zones (ap-southeast-2a/b) │
   │                                                               │
   │  [ Public Subnets ]                                           │
   │    • Application Load Balancer (ALB) — *.elb.amazonaws.com    │
   │    • Free-Tier NAT Instance (t3.micro) for private outbound   │
   │                                │                              │
   │  [ Private App Subnets ]       ▼ (HTTP :5000)                 │
   │    • Auto Scaling Group: EC2 (t3.micro) running Docker        │
   │    • AWS Lambda (SQS Order Processor: PENDING -> CONFIRMED)   │
   │      (No Public IP | Outbound via NAT Instance + S3 Endpoint) │
   │                                │                              │
   │  [ Private DB Subnets ]        ▼ (PostgreSQL :5432)           │
   │    • Amazon RDS PostgreSQL 16 (Single-AZ, isolated)           │
   └───────────────────────────────────────────────────────────────┘
          │                    │                     │
          ▼ (S3 Gateway EP)    ▼ (via NAT Instance)  ▼ (Terraform)
   ┌───────────────────────────────────────────────────────────────┐
   │  AWS Regional / Global Managed Services (Outside the VPC)     │
   │  • Amazon S3 (Product Images & Terraform Remote State)        │
   │  • Amazon ECR (Docker Images)  • Amazon SQS (Order Queue+DLQ) │
   │  • Amazon DynamoDB (TF Lock)   • IAM, SSM, CloudWatch/Trail   │
   └───────────────────────────────────────────────────────────────┘
```

---

## Key Engineering Highlights
- **Zero-Trust Networking:** Chained Security Groups (`ALB SG → App SG → RDS SG`), zero public SSH (port `22` closed; **AWS SSM Session Manager** used instead), private S3 bucket with pre-signed URLs, and DB credentials injected via **SSM Parameter Store**.
- **Strict \$0.00 / Free-Tier Guardrails:** Uses a `t3.micro` NAT Instance instead of a ~\$32/mo NAT Gateway, free ALB DNS instead of Route 53, Single-AZ RDS (`db.t3.micro`), and full `terraform destroy` reproducibility.
- **GitOps CI/CD (`.github/workflows/terraform.yml`):** Automated `terraform fmt`, `validate`, `tfsec` security scan, `terraform plan` PR comments, and a **Manual Approval Gate** before `terraform apply` or `terraform destroy`.
- **Observability:** CloudWatch Alarms (`ALB 5XX`, `Unhealthy Targets`, `ASG High CPU`) and AWS CloudTrail audit logging.

---

## Architecture Trade-Offs (ADR)

| Decision | Chosen Approach | Alternative | Trade-Off & Reasoning |
| :--- | :--- | :--- | :--- |
| **Compute** | EC2 (`t3.micro`) + Docker + ASG | ECS Fargate | Stays within the 750-hr Free Tier while demonstrating OS, networking, and IAM Instance Profile fundamentals. |
| **Database** | Single-AZ RDS PostgreSQL | Multi-AZ + Read Replica | Keeps cost at \$0.00; Multi-AZ and Read Replicas are the immediate production upgrade to eliminate DB SPOF and read bottlenecks. |
| **NAT** | Free-Tier `t3.micro` NAT Instance | Managed NAT Gateway | Avoids ~\$32.40/mo fixed cost while preserving full 3-tier private subnet isolation. |
| **Access** | AWS SSM Session Manager | Public Bastion Host (SSH) | Eliminates port `22` attack surface and SSH key management overhead. |
| **Decoupling** | Amazon SQS (+ DLQ) + AWS Lambda | Synchronous Checkout | Prevents slow background tasks from blocking user checkout; Lambda confirms orders (`PENDING` → `CONFIRMED`) asynchronously. |

---

## Quick Start

### 1. Run Locally (Docker Compose)
```bash
cd app
docker compose up --build
```
Open `http://localhost:5000` (and `/health`).

### 2. Deploy to AWS (Terraform)
```bash
# 1. Bootstrap remote state (S3 + DynamoDB) once
cd terraform/bootstrap
terraform init && terraform apply

# 2. Configure dev backend (copy backend.hcl.example -> backend.hcl)
cd ../environments/dev
terraform init -backend-config=backend.hcl

# 3. Create ECR, push Docker image, then apply full stack
terraform apply -target=module.compute.aws_ecr_repository.app
# (docker build & docker push to ECR)
terraform apply

# 4. Tear down when finished to stay at $0.00
terraform destroy
```
