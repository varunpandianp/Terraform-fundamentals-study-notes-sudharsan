
# Terraform Practical 01 – S3 Bucket, Versioning, Lifecycle Policy and Remote State

**Level:** Intermediate  
**Cloud:** AWS  
**Region:** ap-south-1 (Mumbai)

## Objective

Build an AWS S3 bucket using Terraform, enable versioning, configure encryption, block public access, configure lifecycle management, and finally use the S3 bucket as Terraform remote state storage.

We will complete this practical in two phases:

1. Create and configure the S3 backend bucket using Terraform.
2. Configure another Terraform project to store its state remotely in S3.

**Important:** The backend S3 bucket must exist before Terraform can initialize an S3 backend.

---

# 1. Architecture

```text
Developer Workstation
        |
        | Terraform
        |
        v
Bootstrap Terraform Project
        |
        | Creates
        v
AWS S3 Backend Bucket
        |
        |-- Versioning Enabled
        |-- Encryption Enabled
        |-- Public Access Blocked
        |-- Lifecycle Policy
        |
        v
Workload Terraform Project
        |
        |-- Remote State File
        |-- State Lock File
        |
        v
AWS Infrastructure
```

## Components

| Component | Purpose |
|---|---|
| S3 Bucket | Stores Terraform state |
| Versioning | Preserves previous object versions |
| Encryption | Protects stored state |
| Lifecycle Policy | Manages older object versions |
| State File | Tracks infrastructure resources |
| Lock File | Prevents concurrent state modifications |

---

# 2. Prerequisites

Check Terraform installation:

```bash
terraform version
```

Check AWS CLI:

```bash
aws --version
```

Check AWS authentication:

```bash
aws sts get-caller-identity
```

Ensure your AWS IAM identity has the required S3 permissions.

Prefer AWS IAM Identity Center/SSO or IAM roles instead of hardcoding AWS access keys.

---

# 3. Project Folder Structure

Create the project:

```bash
mkdir terraform-s3-backend-practical

cd terraform-s3-backend-practical

mkdir 01-bootstrap-s3

mkdir 02-workload-remote-state
```

Expected structure:

```text
terraform-s3-backend-practical/
|
|-- 01-bootstrap-s3/
|   |-- versions.tf
|   |-- provider.tf
|   |-- variables.tf
|   |-- main.tf
|   |-- outputs.tf
|   `-- terraform.tfvars
|
`-- 02-workload-remote-state/
    |-- versions.tf
    |-- provider.tf
    |-- backend.tf
    |-- main.tf
    `-- outputs.tf
```

---

# PHASE A – CREATE S3 BUCKET USING TERRAFORM

# 4. Configure Terraform Provider

Move into the bootstrap folder:

```bash
cd 01-bootstrap-s3
```

Create `versions.tf`:

```hcl
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

Create `provider.tf`:

```hcl
provider "aws" {
  region = var.aws_region
}
```

Explanation:

- `required_version`: Specifies Terraform version requirements.
- `required_providers`: Defines the AWS provider.
- `provider`: Configures AWS region.
- AWS credentials are obtained through the AWS credential chain.

# 5. Create Variables

Create `variables.tf`:

```hcl
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "noncurrent_version_expiration_days" {
  description = "Retention period for old object versions"
  type        = number
  default     = 90
}
```

Create `terraform.tfvars`:

```hcl
bucket_name = "your-unique-terraform-state-bucket-2026"
```

Replace the example with your own globally unique bucket name.

# 6. Create S3 Bucket

Create `main.tf`:

```hcl
resource "aws_s3_bucket" "terraform_state" {

  bucket = var.bucket_name

  tags = {
    Name        = "Terraform Remote State"
    Environment = "Shared"
    ManagedBy   = "Terraform"
    Purpose     = "Terraform State Storage"
  }
}
```

Explanation:

- `aws_s3_bucket`: Creates the S3 bucket.
- `bucket`: Specifies the bucket name.
- `tags`: Adds resource identification metadata.

# 7. Enable S3 Bucket Versioning

Add to `main.tf`:

```hcl
resource "aws_s3_bucket_versioning" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

Why enable versioning?

Suppose Terraform updates its state file multiple times.

Without versioning:
- The previous object version is overwritten.

With versioning:
- S3 retains previous object versions.
- Previous versions can be recovered.
- Accidental overwrites can be reversed.

Example:

```text
terraform.tfstate

Version 1
Version 2
Version 3
Version 4 (Current)
```

# 8. Enable S3 Encryption

Add to `main.tf`:

```hcl
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
```

Explanation:

- Enables default server-side encryption.
- `AES256` uses SSE-S3.
- Protects stored Terraform state objects.

For production environments requiring customer-managed encryption keys, consider SSE-KMS.

# 9. Block Public Access

Add to `main.tf`:

```hcl
resource "aws_s3_bucket_public_access_block" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
```

Why?

Terraform state may contain sensitive infrastructure information.

We should never expose the state bucket publicly.

# 10. Configure S3 Lifecycle Policy

Add to `main.tf`:

```hcl
resource "aws_s3_bucket_lifecycle_configuration" "terraform_state" {

  bucket = aws_s3_bucket.terraform_state.id

  rule {
    id     = "expire-old-noncurrent-versions"
    status = "Enabled"

    filter {
      prefix = ""
    }

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }
  }

  rule {
    id     = "abort-incomplete-multipart-uploads"
    status = "Enabled"

    filter {
      prefix = ""
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.terraform_state
  ]
}
```

## Understanding Lifecycle Rules

### Rule 1 – Expire Noncurrent Versions

```hcl
noncurrent_version_expiration {
  noncurrent_days = 90
}
```

What happens?

1. Terraform updates the state file.
2. S3 creates a new object version.
3. Previous version becomes noncurrent.
4. After the configured retention period, S3 expires the noncurrent version.

Important:

This rule does not expire the current state object.

### Rule 2 – Abort Incomplete Multipart Uploads

```hcl
abort_incomplete_multipart_upload {
  days_after_initiation = 7
}
```

What happens?

If an upload starts but never completes, S3 automatically cleans up the incomplete multipart upload after seven days.

**Production note:** Configure retention according to recovery and compliance requirements. Lifecycle actions are asynchronous.

# 11. Configure Outputs

Create `outputs.tf`:

```hcl
output "terraform_state_bucket_name" {

  description = "Terraform state bucket name"

  value = aws_s3_bucket.terraform_state.bucket
}

output "terraform_state_bucket_arn" {

  description = "Terraform state bucket ARN"

  value = aws_s3_bucket.terraform_state.arn
}
```

# 12. Terraform Execution Commands

Run the following commands:

### Initialize Terraform

```bash
terraform init
```

### Format Terraform code

```bash
terraform fmt -recursive
```

### Validate configuration

```bash
terraform validate
```

### Generate execution plan

```bash
terraform plan
```

### Create infrastructure

```bash
terraform apply
```

Confirm the operation.

Expected resources:

1. S3 bucket.
2. S3 versioning.
3. S3 encryption.
4. S3 public access block.
5. S3 lifecycle configuration.

Verify resources:

```bash
terraform state list
```

Expected:

```text
aws_s3_bucket.terraform_state

aws_s3_bucket_versioning.terraform_state

aws_s3_bucket_server_side_encryption_configuration.terraform_state

aws_s3_bucket_public_access_block.terraform_state

aws_s3_bucket_lifecycle_configuration.terraform_state
```

---

# 13. Verify S3 Using AWS CLI

Check bucket versioning:

```bash
aws s3api get-bucket-versioning \
  --bucket your-unique-terraform-state-bucket-2026
```

Expected:

```json
{
  "Status": "Enabled"
}
```

Check encryption:

```bash
aws s3api get-bucket-encryption \
  --bucket your-unique-terraform-state-bucket-2026
```

Check public access:

```bash
aws s3api get-public-access-block \
  --bucket your-unique-terraform-state-bucket-2026
```

Check lifecycle:

```bash
aws s3api get-bucket-lifecycle-configuration \
  --bucket your-unique-terraform-state-bucket-2026
```

## AWS Console Verification

Navigate to:

```text
AWS Console
    |
    v
S3
    |
    v
Buckets
    |
    v
Your Terraform State Bucket
```

Verify:

1. Properties → Bucket Versioning → Enabled.
2. Properties → Default Encryption → SSE-S3.
3. Permissions → Block Public Access → Enabled.
4. Management → Lifecycle Rules → Rules Enabled.

**Phase A completed:** S3 backend infrastructure is ready.

