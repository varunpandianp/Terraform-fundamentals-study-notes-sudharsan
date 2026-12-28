Note: The bootstrap project's Terraform state is still stored locally.

---

# PHASE B – CONFIGURE TERRAFORM REMOTE STATE

# 14. Create Workload Project

Move into the second project:

```bash
cd ../02-workload-remote-state
```

This project will use the S3 bucket created in Phase A.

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
  region = "ap-south-1"
}
```

# 15. Configure Remote Backend

Create `backend.tf`:

```hcl
terraform {

  backend "s3" {

    bucket       = "your-unique-terraform-state-bucket-2026"

    key          = "dev/terraform.tfstate"

    region       = "ap-south-1"

    encrypt      = true

    use_lockfile = true

  }
}
```

Replace the bucket name with your actual S3 bucket name.

## Understanding Backend Arguments

| Argument | Purpose |
|---|---|
| bucket | Existing S3 bucket |
| key | State object location |
| region | S3 bucket region |
| encrypt | Encrypts the state object |
| use_lockfile | Enables native S3 locking |

The `key` specifies the state object's location inside S3.

Example:

```text
S3 Bucket
    |
    |-- dev/
    |     terraform.tfstate
    |
    |-- prod/
    |     terraform.tfstate
    |
    |-- staging/
          terraform.tfstate
```

Each environment should have a separate state key.

# 16. Create Sample Infrastructure

Create `main.tf`:

```hcl
resource "aws_s3_bucket" "application_data" {

  bucket = "your-unique-application-data-bucket-2026"

  tags = {
    Name        = "Application Data"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}
```

Create `outputs.tf`:

```hcl
output "application_bucket_name" {

  value = aws_s3_bucket.application_data.bucket

}
```

Use a different globally unique bucket name for this application resource.

# 17. Initialize Remote Backend

Run:

```bash
terraform init
```

If you have an existing local state file in this workload project and want to migrate it:

```bash
terraform init -migrate-state
```

Terraform will ask for confirmation to migrate the existing state.

Understand:

1. Terraform reads the backend configuration.
2. Terraform connects to S3.
3. Terraform checks the configured state location.
4. Existing local state is migrated if applicable.
5. Future state operations use the S3 backend.

Do not use `-reconfigure` as a substitute for migrating existing state.

# 18. Apply and Verify Remote State

Run:

```bash
terraform fmt -recursive

terraform validate

terraform plan

terraform apply
```

Verify state:

```bash
terraform state list
```

Expected:

```text
aws_s3_bucket.application_data
```

Check the S3 state object:

```bash
aws s3 ls \
s3://your-unique-terraform-state-bucket-2026/dev/
```

Expected object:

```text
terraform.tfstate
```

The temporary lock object is:

```text
terraform.tfstate.tflock
```

The lock object normally disappears after Terraform completes its operation.

Run:

```bash
terraform plan
```

Expected:

```text
No changes. Your infrastructure matches the configuration.
```

---

# PHASE C – STATE LOCKING

# 19. Understand Terraform State Locking

Imagine two DevOps engineers working on the same infrastructure.

```text
Engineer A                 Engineer B
    |                          |
    | terraform apply          |
    |                          |
    v                          |
Acquire State Lock             |
    |                          |
    |                    terraform apply
    |                          |
    |                    Attempts Lock
    |                          |
    v                          v
Terraform Executes        Waits or Fails
    |
    v
Updates State
    |
    v
Releases Lock
```

What happens?

1. Engineer A executes Terraform apply.
2. Terraform acquires the S3 lock.
3. Engineer B attempts another Terraform operation.
4. Engineer B cannot acquire the same lock.
5. Engineer A finishes.
6. Terraform releases the lock.
7. Engineer B can proceed.

## Wait for Lock

```bash
terraform apply -lock-timeout=5m
```

Terraform waits up to five minutes to acquire the lock.

## Force Unlock

```bash
terraform force-unlock LOCK_ID
```

Replace `LOCK_ID` with the actual lock ID reported by Terraform.

**Warning:** Never force-unlock while another Terraform operation is running. Confirm that the lock is genuinely stale first.

## Required IAM Permissions

The Terraform execution identity needs appropriate access to:

- `s3:ListBucket`
- `s3:GetObject`
- `s3:PutObject`
- `s3:DeleteObject` for the lock object

Scope permissions to the relevant bucket and state prefix.

For SSE-KMS, grant the necessary KMS permissions as well.

---

# PHASE D – GIT AND SECURITY

# 20. Configure .gitignore

Create `.gitignore` in the project root:

```gitignore
# Terraform working directory
**/.terraform/*

# Terraform state files
*.tfstate
*.tfstate.*
*.tfstate.backup

# Terraform crash logs
crash.log
crash.*.log

# Sensitive variable files
*.tfvars
*.tfvars.json

# Local CLI configuration
.terraformrc
terraform.rc
```

Never commit:

- Terraform state files.
- AWS access keys.
- Secret values.
- Sensitive variable files.
- Terraform working directories.

You can commit non-sensitive Terraform source files such as `.tf` files.

---

# PHASE E – TROUBLESHOOTING

# 21. Common Errors and Solutions

## Error 1 – Bucket Already Exists

Cause:

S3 bucket names must be globally unique.

Solution:

Change the bucket name in `terraform.tfvars`.

```hcl
bucket_name = "another-unique-terraform-state-bucket"
```

Then:

```bash
terraform plan

terraform apply
```

## Error 2 – AccessDenied

Cause:

The current AWS identity does not have the required permissions.

Verify identity:

```bash
aws sts get-caller-identity
```

Check IAM policies, bucket policies and organization-level restrictions.

## Error 3 – Backend Bucket Does Not Exist

Cause:

The backend bucket was not created or the bucket name is incorrect.

Solution:

Complete Phase A and verify the name in `backend.tf`.

Then:

```bash
terraform init
```

## Error 4 – Error Acquiring State Lock

Cause:

Another Terraform process may already hold the state lock.

Solution:

```bash
terraform apply -lock-timeout=5m
```

If the lock is stale, investigate before using force-unlock.

## Error 5 – Backend Configuration Changed

If migrating an existing state:

```bash
terraform init -migrate-state
```

If intentionally reinitializing without migration:

```bash
terraform init -reconfigure
```

Understand the consequences before choosing either option.

## Error 6 – State File Missing

Cause:

State file might have been deleted or moved.

Solution:

1. Stop further infrastructure changes.
2. Check S3 object versions.
3. Verify IAM permissions.
4. Recover the correct state version if available.
5. Verify state consistency before running apply again.

---

# PHASE F – PRACTICAL ASSIGNMENT

# 22. Hands-on Checklist

- [ ] Create Terraform project structure.
- [ ] Configure AWS provider.
- [ ] Create S3 bucket using Terraform.
- [ ] Enable bucket versioning.
- [ ] Enable server-side encryption.
- [ ] Block public access.
- [ ] Configure lifecycle policy.
- [ ] Run terraform init.
- [ ] Run terraform fmt.
- [ ] Run terraform validate.
- [ ] Run terraform plan.
- [ ] Run terraform apply.
- [ ] Verify S3 bucket using AWS CLI.
- [ ] Verify versioning.
- [ ] Verify encryption.
- [ ] Verify lifecycle rules.
- [ ] Create separate workload Terraform project.
- [ ] Configure S3 remote backend.
- [ ] Enable native state locking.
- [ ] Run terraform init.
- [ ] Apply sample infrastructure.
- [ ] Verify terraform.tfstate in S3.
- [ ] Understand state locking.
- [ ] Configure Git ignore.
- [ ] Capture screenshots and document the practical.

---

# PHASE G – INTERVIEW QUESTIONS

# 23. Terraform Remote State Interview Questions

### Q1. Why do we need remote state?

Remote state allows multiple engineers to work with centralized infrastructure state instead of maintaining separate local state files.

### Q2. Why should the S3 bucket be created before configuring the backend?

The S3 backend requires an existing bucket to store the Terraform state.

### Q3. Why enable S3 versioning?

To preserve previous object versions and support recovery from accidental overwrites or deletions.

### Q4. What is an S3 lifecycle policy?

It defines automated actions for managing object versions, transitions and expiration.

### Q5. Does noncurrent version expiration delete the current state file?

No. It expires noncurrent versions, not the current object version.

### Q6. What is `use_lockfile = true`?

It enables native S3 state locking using a separate lock object.

### Q7. What is the difference between state locking and versioning?

- Versioning preserves historical object versions.
- Locking prevents concurrent state modifications.

### Q8. What happens if two engineers execute Terraform apply simultaneously?

One process acquires the lock. The other waits or fails to acquire it until the lock is released.

### Q9. What is the purpose of force-unlock?

It releases a stale Terraform state lock after confirming no active operation is running.

### Q10. Can multiple Terraform projects use one S3 bucket?

Yes. Each project should use a different state key and appropriate access permissions.

### Q11. Why should we not store Terraform state in GitHub?

State may contain sensitive values and infrastructure information. Use protected remote storage.

### Q12. What happens if the S3 backend bucket is deleted?

Terraform loses access to its remote state. Infrastructure may still exist, but state recovery is required before normal management can continue.

---

# 24. Final Expected Architecture

```text
AWS ACCOUNT
|
|-- S3: Terraform Backend Bucket
|   |
|   |-- Versioning: Enabled
|   |-- Encryption: Enabled
|   |-- Public Access: Blocked
|   |-- Lifecycle Policy: Configured
|   |
|   |-- dev/
|   |    |-- terraform.tfstate
|   |    `-- terraform.tfstate.tflock (temporary)
|   |
|   `-- prod/
|        `-- terraform.tfstate
|
`-- S3: Application Data Bucket
     |
     `-- Managed by Workload Terraform Project
```

# 25. Practical Completion Criteria

You have completed this practical when:

1. You successfully create the backend S3 bucket using Terraform.
2. Versioning is enabled and verified.
3. Encryption is enabled and verified.
4. Public access is blocked.
5. Lifecycle rules are configured and verified.
6. The workload project initializes with an S3 backend.
7. The remote state file is visible in S3.
8. You understand state locking and state recovery.

---

## Next Practical

**Terraform State Management Commands**

Topics:

1. terraform state list
2. terraform state show
3. terraform state mv
4. terraform state rm
5. terraform state pull
6. terraform state push
7. terraform import
8. State backup and recovery
9. Real-world state troubleshooting
