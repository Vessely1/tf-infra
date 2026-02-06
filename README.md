# Terraform Infrastructure - Cloudflare + AWS

This repository contains Terraform configuration that provisions and manages a small but production-style infrastructure using **Cloudflare** and **AWS**.

## Architecture Overview

**Domain**
- Root domain: `vesselyi.pp.ua` (managed in Cloudflare)
- Subdomain delegated to AWS: `aws.vesselyi.pp.ua`

**AWS**
- Route53 Hosted Zone for `aws.vesselyi.pp.ua`
- Two EC2 instances:
  - **web_server**
    - Public EC2 instance
    - Open to the world on ports **22 (SSH), 80 (HTTP), 443 (HTTPS)**
  - **app**
    - Private EC2 instance (no public IP)
    - Port **8080 доступний тільки з web_server**
- DNS records:
  - `web.aws.vesselyi.pp.ua` → public IP of web server
  - `app.aws.vesselyi.pp.ua` → private IP of app server

**Security**
- Security Groups enforce:
  - Public access only to web server
  - Internal-only access to app server on port 8080
- SSH access implemented via **SSH Agent Forwarding** (no private keys stored on servers)

**Terraform Backend**
- Remote backend using:
  - **S3** for state storage
  - **DynamoDB** for state locking

---

## Repository Structure

```
.
├── README.md
└── infra
    ├── bootstrap
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── main
        ├── cloudflare.tf
        ├── route53.tf
        ├── route53_records.tf
        ├── ec2.tf
        ├── security_groups.tf
        ├── key_pair.tf
        ├── outputs.tf
        └── versions.tf
```

- `infra/bootstrap` - creates S3 bucket and DynamoDB table for Terraform backend
- `infra/main` - main infrastructure (Cloudflare, Route53, EC2, Security Groups)

---

## Prerequisites

- Terraform >= 1.5
- AWS credentials configured (`aws configure`)
- Cloudflare API Token with permissions:
  - Zone → DNS → Edit (for `vesselyi.pp.ua`)
- SSH key generated locally (`~/.ssh/vesselyi-key`)

---

## Usage

### 1. Bootstrap Terraform Backend

```bash
cd infra/bootstrap
terraform init
terraform apply -var="state_bucket_name=<your-unique-s3-bucket-name>"
```

This creates:
- S3 bucket for Terraform state
- DynamoDB table for state locking

---

### 2. Configure Cloudflare Token

Create file **infra/main/terraform.tfvars** (DO NOT COMMIT):

```hcl
cloudflare_api_token = "YOUR_CLOUDFLARE_API_TOKEN"
```

---

### 3. Deploy Main Infrastructure

```bash
cd infra/main
terraform init
terraform apply
```

---

## Verification

### DNS
```bash
dig NS aws.vesselyi.pp.ua +short
dig A web.aws.vesselyi.pp.ua +short
dig A app.aws.vesselyi.pp.ua +short
```

### SSH Access

**Web server (public):**
```bash
ssh -i ~/.ssh/vesselyi-key ec2-user@web.aws.vesselyi.pp.ua
```

**App server (private, via web using agent forwarding):**
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/vesselyi-key
ssh -A -i ~/.ssh/vesselyi-key ec2-user@web.aws.vesselyi.pp.ua
ssh ec2-user@app.aws.vesselyi.pp.ua
```

### Network Rules Validation

From local machine:
```bash
curl -m 3 http://app.aws.vesselyi.pp.ua:8080
```
Expected: **timeout / no connection**

From web server:
```bash
curl http://app.aws.vesselyi.pp.ua:8080
```
Expected: **connection allowed** (service may not be running)

---

## Terraform Outputs

```bash
terraform output
```

Example:
```
web_dns        = web.aws.vesselyi.pp.ua
web_public_ip = 63.178.x.x
app_dns        = app.aws.vesselyi.pp.ua
app_private_ip = 172.31.x.x
```

---

## Destroy Infrastructure

```bash
cd infra/main
terraform destroy
```

---

## Notes

- `.terraform.lock.hcl` **is committed** (best practice)
- `terraform.tfvars` and `.tfstate` files are **not committed**
- Infrastructure is fully reproducible using Terraform
