# Terraform Remote State, State Locking and Terraform Import

## 1. What Is Terraform State File?

Terraform maintains a state file to remember the infrastructure it manages.

The default state file name is:

```text
terraform.tfstate
```

When we execute:

```bash
terraform apply
```

Terraform creates infrastructure in AWS and records information about the managed resources in the state file.

For example, when Terraform creates an EC2 instance, the state file stores information such as:

- EC2 instance ID
- AMI ID
- Instance type
- Subnet ID
- Security Group IDs
- Resource attributes
- Resource dependencies
- Terraform resource addresses

### Example

Terraform configuration:

```hcl
resource "aws_instance" "my_server" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "terraform-server"
  }
}
```

After applying this configuration, Terraform stores the EC2 instance information in `terraform.tfstate`.

Example conceptual state information:

```json
{
  "resources": [
    {
      "type": "aws_instance",
      "name": "my_server",
      "instances": [
        {
          "attributes": {
            "id": "i-0123456789abcdef0",
            "instance_type": "t2.micro",
            "ami": "ami-xxxxxxxx"
          }
        }
      ]
    }
  ]
}
```

This is a simplified illustration, not a complete Terraform state file.

## 2. Why Does Terraform Need a State File?

Imagine you create infrastructure using Terraform:

- 1 VPC
- 2 Subnets
- 1 Internet Gateway
- 1 Route Table
- 1 Security Group
- 2 EC2 instances

Terraform needs to know which AWS resources belong to its configuration.

The state file maintains the mapping between Terraform resource addresses and real AWS resource IDs.

Example:

| Terraform resource address | Actual AWS resource ID |
|---|---|
| `aws_vpc.main` | `vpc-0123456789` |
| `aws_subnet.public` | `subnet-0123456789` |
| `aws_instance.web` | `i-0123456789` |
| `aws_security_group.web_sg` | `sg-0123456789` |

### How does Terraform use the state file?

When you execute:

```bash
terraform plan
```

Terraform compares:

1. Your Terraform configuration files.
2. The existing Terraform state.
3. The actual infrastructure in AWS, refreshed through provider operations.

Based on this comparison, Terraform determines what needs to be created, updated or destroyed.

## 3. What Is the Problem With Local State?

By default, Terraform stores its state file locally:

```text
terraform.tfstate
```

Consider a company with five DevOps engineers.

- Engineer A creates a VPC.
- Engineer B creates EC2 instances.
- Engineer C modifies Security Groups.
- Engineer D updates the Load Balancer.
- Engineer E manages Auto Scaling.

If each engineer has a separate local state file, they may not have the same understanding of the infrastructure.

### Problems with local state

**Problem 1: Different state files**

Each engineer may have a different local copy of the state file.

**Problem 2: Collaboration issues**

When one engineer creates a resource, other engineers may not know about it.

**Problem 3: State file loss**

If a developer's laptop crashes or the state file is deleted, Terraform may lose its resource mapping.

**Problem 4: Concurrent operations**

Two engineers may execute `terraform apply` simultaneously using different state copies.

**Problem 5: Sensitive information**

Terraform state can contain sensitive information, including values that are marked sensitive in configuration.

Therefore, state files must be protected.

## 4. What Is Remote State?

Remote state means storing the Terraform state file in a remote storage system instead of keeping the authoritative state only on an engineer's local machine.

For AWS infrastructure, a common solution is:

**Amazon S3 as the remote backend.**

Instead of storing the state file locally:

```text
Developer Laptop
    |
    └── terraform.tfstate
```

We store it in an S3 bucket:

```text
Developer A ──────┐
                  |
Developer B ──────┼──── Terraform
                  |        |
Developer C ──────┘        |
                           v
                       AWS S3
                           |
                    terraform.tfstate
```

Every engineer working with the same backend configuration and workspace accesses the same remote state.

## 5. Why Do We Store Terraform State in AWS S3?

Amazon S3 provides durable, centrally managed object storage.

### Benefits of storing state in S3

**1. Centralized state management**

All engineers can access the same authoritative state through the configured backend.

**2. Collaboration**

Teams can work with the same infrastructure state rather than maintaining independent local copies.

**3. Durability**

S3 is designed for high durability and protects stored objects against many infrastructure failures.

**4. Versioning**

S3 bucket versioning can preserve previous versions of the state object.

If a state file is accidentally overwritten, an administrator can recover an earlier version.

**5. Access control**

IAM policies and bucket policies can control who can read or modify the state file.

**6. Encryption**

S3 supports encryption at rest, including SSE-S3 and SSE-KMS.

**7. Centralized backup and recovery**

State object versions can help recover from accidental changes.

### Important security note

Terraform state can contain sensitive values. Protect the bucket with:

- S3 Block Public Access.
- Encryption at rest.
- IAM least-privilege permissions.
- Bucket versioning.
- TLS for data in transit.
- Appropriate access logging and monitoring.

Never commit state files to GitHub.

## 6. Create an S3 Bucket for Terraform Remote State

Before configuring the S3 backend, create an S3 bucket.

Example:

```text
Bucket name: my-company-terraform-state
Region: us-west-2
Versioning: Enabled
Encryption: Enabled
Block public access: Enabled
```

The bucket must exist before Terraform initializes the S3 backend.

You can create it through the AWS Console or a separate bootstrap Terraform configuration.

### Why enable S3 versioning?

Suppose your current state file contains:

```text
terraform.tfstate version 1
```

After an infrastructure change, Terraform updates the state:

```text
terraform.tfstate version 2
```

With S3 versioning enabled, the previous object version is retained.

This gives you a recovery mechanism if the state object is accidentally overwritten or corrupted.

Important: S3 versioning is not a substitute for state locking.

## 7. Configure Terraform S3 Backend

Create a file named:

`backend.tf`

```hcl
terraform {
  backend "s3" {
    bucket       = "my-company-terraform-state"
    key          = "dev/terraform.tfstate"
    region       = "us-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
```

### Explanation of each argument

**bucket**

```hcl
bucket = "my-company-terraform-state"
```

The existing S3 bucket where Terraform will store the state object.

**key**

```hcl
key = "dev/terraform.tfstate"
```

The object key (path) inside the S3 bucket.

It identifies where the state file will be stored.

Example:

```text
my-company-terraform-state/
│
├── dev/
│   └── terraform.tfstate
│
├── staging/
│   └── terraform.tfstate
│
└── prod/
    └── terraform.tfstate
```

These are separate state objects.

**region**

```hcl
region = "us-west-2"
```

The AWS region where the S3 bucket is located.

**encrypt**

```hcl
encrypt = true
```

Enables server-side encryption for the state object.

**use_lockfile**

```hcl
use_lockfile = true
```

Enables S3-based state locking using a lock file.

Important: Current Terraform S3 backend supports native S3 lock files. The older DynamoDB-based locking mechanism is deprecated. For new practicals, use `use_lockfile = true`.

## 8. What Is State Locking?

Imagine two DevOps engineers working on the same Terraform project.

Engineer A executes:

```bash
terraform apply
```

At the same time, Engineer B executes:

```bash
terraform apply
```

Both engineers may attempt to modify the same infrastructure state.

This can result in conflicting updates or state corruption.

Terraform state locking prevents concurrent state-modifying operations.

### How does state locking work?

When Engineer A starts a state-changing operation:

1. Terraform attempts to acquire the state lock.
2. Terraform creates a lock file in S3.
3. Terraform performs the state-changing operation.
4. Terraform updates the state file.
5. Terraform releases the lock file.

If Engineer B tries to run a conflicting operation while Engineer A holds the lock, Terraform waits or returns a lock error rather than proceeding concurrently.

### Architecture

```text
              Engineer A
                  |
              terraform apply
                  |
                  v
          Terraform S3 Backend
                  |
          Acquire State Lock
                  |
                  v
          S3 Lock Object Created
                  |
                  v
          Update Infrastructure
                  |
                  v
          Update State File
                  |
                  v
          Release State Lock
```

Engineer B must wait until the lock is released before a conflicting operation can proceed.

## 9. What Is `use_lockfile = true`?

Example:

```hcl
terraform {
  backend "s3" {
    bucket       = "my-company-terraform-state"
    key          = "dev/terraform.tfstate"
    region       = "us-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
```

When `use_lockfile = true`, Terraform uses an S3 object as a state lock.

For the state object:

```text
dev/terraform.tfstate
```

The corresponding lock object is:

```text
dev/terraform.tfstate.tflock
```

During a state-changing operation, Terraform creates and uses the lock object.

After a successful operation, Terraform removes the lock object.

### Important distinction

| S3 object | Purpose |
|---|---|
| `terraform.tfstate` | Actual Terraform state |
| `terraform.tfstate.tflock` | Temporary state lock |

The lock object is not your infrastructure state file.

Do not manually modify the lock object while Terraform is running.

## 10. Required IAM Permissions for S3 Backend

The AWS identity used by Terraform needs appropriate S3 permissions.

For an S3 backend with native lock files, the permissions commonly include:

### State object permissions

- `s3:ListBucket` for the relevant bucket and prefix.
- `s3:GetObject` on the state object.
- `s3:PutObject` on the state object.

### Lock object permissions

- `s3:GetObject` on the `.tflock` object.
- `s3:PutObject` on the `.tflock` object.
- `s3:DeleteObject` on the `.tflock` object.

Terraform does not normally need `s3:DeleteObject` on the state object for ordinary state management.

If you use a customer-managed KMS key, the identity also needs the relevant KMS permissions.

For production, scope permissions to the exact bucket and state prefix rather than granting unrestricted access.

## 11. Initialize Remote Backend

After creating the S3 bucket and configuring `backend.tf`, run:

```bash
terraform init
```

Terraform initializes the backend.

If your configuration previously used local state, Terraform may ask:

```text
Do you want to copy existing state to the new backend?
```

Choose:

```text
yes
```

This migrates the existing state to S3.

Important:

- Back up your existing local state before migration.
- Do not delete the local backup until migration is verified.
- Ensure the S3 bucket and permissions are correct.
- Do not run multiple state migrations concurrently.

After migration, the S3 object becomes the authoritative state for that backend and workspace.

## 12. How to Verify Remote State

Run:

```bash
terraform init
terraform plan
```

Then open:

AWS Console → S3 → Your bucket → `dev/`

You should see:

```text
terraform.tfstate
```

You may also see the `.tflock` object temporarily while a Terraform operation is running.

After the operation completes successfully, the lock object should disappear.

You can also inspect the configured backend:

```bash
terraform state list
```

This displays resource addresses in the current Terraform state.

Important: `terraform state list` does not display the S3 bucket contents. It displays the resources tracked by the current state.

## 13. What Is a Shared Terraform State File?

A shared state file means multiple engineers use the same remote backend configuration and the same workspace.

Example:

```text
DevOps Team
    |
    +---- Engineer A
    |
    +---- Engineer B
    |
    +---- Engineer C
             |
             v
       Terraform Backend
             |
             v
          AWS S3
             |
             v
       dev/terraform.tfstate
```

All engineers must use:

- The same backend bucket.
- The same backend key.
- The same workspace.
- Compatible Terraform configuration.
- Appropriate AWS permissions.

### Example team workflow

Engineer A:

```bash
terraform init
terraform plan
terraform apply
```

Engineer B:

```bash
terraform init
terraform plan
```

Engineer B reads the same remote state, so Terraform can identify resources already managed by the shared configuration.

### Important

Remote state does not automatically synchronize different Terraform configurations or make concurrent applies safe at every organizational level.

A team should coordinate changes, use code reviews and CI/CD controls, and avoid multiple independent configurations managing the same resources.

## 14. What Is a Terraform State Lock Error?

Sometimes Terraform displays an error like:

```text
Error acquiring the state lock

Error message:
ConditionalCheckFailedException
```

Or:

```text
Error acquiring the state lock

Lock Info:
ID:        xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
Operation: OperationTypeApply
Who:       engineer@machine
```

This means Terraform could not acquire the lock because another operation currently holds it, or a previous operation left a stale lock.

### Why can a lock remain?

Possible reasons:

1. Terraform process crashed.
2. Terminal was closed during an operation.
3. Network connectivity was lost.
4. CI/CD job was interrupted.
5. Terraform process was forcefully terminated.

Do not immediately assume every lock is stale.

## 15. How to Release a Terraform State Lock

First, check whether another Terraform operation is running.

If another engineer or CI/CD pipeline is currently applying infrastructure, wait for it to finish.

If the lock is genuinely stale, Terraform provides:

```bash
terraform force-unlock LOCK_ID
```

Example:

```bash
terraform force-unlock 12345678-abcd-1234-abcd-123456789012
```

Terraform will ask for confirmation.

Only proceed when you are certain that the original operation is no longer running.

### What is LOCK_ID?

The lock ID identifies the lock that Terraform failed to acquire.

You can find it in the state lock error output.

### What does force-unlock do?

It removes the existing lock so another Terraform operation can proceed.

It does not:

- Destroy EC2 instances.
- Delete the Terraform state file.
- Roll back infrastructure.
- Automatically fix state corruption.

### Important safety precautions

Never force-unlock a state while another Terraform process is actively modifying it.

Doing so can allow multiple processes to modify the same state and cause state corruption.

Do not manually delete `.tflock` from S3 as your normal unlock procedure. Prefer `terraform force-unlock` after verifying the lock is stale.

## 16. What Is Terraform Import?

Terraform import is used when infrastructure already exists in AWS but is not yet managed by the Terraform state.

Example:

Suppose someone created an EC2 instance manually through the AWS Console.

```text
AWS Console
    |
    v
Manually created EC2 instance
    |
    v
Terraform does not track this instance
```

Now your organization wants to manage that EC2 instance using Terraform.

Instead of deleting and recreating it, you can import the existing instance into Terraform state.

This is the purpose of Terraform import.

### Why do we need Terraform import?

Real-world companies often have infrastructure created through:

- AWS Management Console.
- AWS CLI.
- CloudFormation.
- Other automation tools.
- Previous manual administration.

When migrating existing infrastructure to Terraform, importing resources allows Terraform to start managing those resources without recreating them.

## 17. Terraform Import Example

Suppose you have an existing EC2 instance:

```text
EC2 Instance ID:
i-0123456789abcdef0
```

You want to manage it using Terraform.

### Step 1: Write a resource block

Create `ec2.tf`:

```hcl
resource "aws_instance" "existing_server" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "existing-server"
  }
}
```

The configuration must describe the actual existing EC2 instance sufficiently to avoid unintended changes after import.

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Import the existing EC2 instance

```bash
terraform import aws_instance.existing_server i-0123456789abcdef0
```

Understand the command:

```text
terraform import
    |
    +---- aws_instance.existing_server
    |        Terraform resource address
    |
    +---- i-0123456789abcdef0
             Existing AWS EC2 instance ID
```

Terraform reads the existing EC2 instance and associates it with the resource address in the state file.

### Step 4: Verify the imported resource

```bash
terraform state list
```

Expected:

```text
aws_instance.existing_server
```

### Step 5: Inspect imported state

```bash
terraform state show aws_instance.existing_server
```

This displays the imported resource attributes.

### Step 6: Run Terraform plan

```bash
terraform plan
```

Compare the Terraform configuration with the imported resource.

If there are differences, Terraform may propose updates or replacements.

Update your configuration to match the real infrastructure before applying changes.

Important:

Importing a resource does not automatically generate a complete Terraform configuration in the traditional CLI import workflow.

You must write and maintain the resource configuration yourself.

## 18. Terraform Import Block – Modern Declarative Approach

Terraform also supports an `import` block.

Example:

```hcl
import {
  to = aws_instance.existing_server
  id = "i-0123456789abcdef0"
}
```

Resource configuration:

```hcl
resource "aws_instance" "existing_server" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "existing-server"
  }
}
```

Run:

```bash
terraform plan
```

Terraform displays the import operation in the plan.

Then:

```bash
terraform apply
```

Terraform imports the existing instance into the state.

### CLI Import vs Import Block

| Feature | CLI `terraform import` | Declarative `import` block |
|---|---|---|
| Command | `terraform import ADDRESS ID` | `terraform plan` and `apply` |
| Import definition | CLI arguments | HCL configuration |
| Plan review before import | Not through the import command itself | Yes |
| Resource configuration | Must be written | Must be written |
| Automation | Possible, but command-oriented | Fits configuration-driven workflows |

## 19. What Is the Difference Between Terraform Import and Data Block?

This is one of the most important Terraform interview questions.

Both Terraform import and data sources can work with existing AWS infrastructure, but their purposes are different.

### Data Block

A data block reads information about an existing resource.

Example:

```hcl
data "aws_vpc" "existing_vpc" {
  id = "vpc-0123456789abcdef0"
}
```

Now you can use:

```hcl
data.aws_vpc.existing_vpc.id
```

You can use the fetched VPC ID to create a subnet:

```hcl
resource "aws_subnet" "new_subnet" {
  vpc_id     = data.aws_vpc.existing_vpc.id
  cidr_block = "10.0.10.0/24"
}
```

The VPC remains an externally managed resource. Terraform does not add it to the managed resource state as an `aws_vpc` resource.

### Terraform Import

Import brings an existing resource into Terraform's managed state at a resource address.

Example:

```hcl
resource "aws_vpc" "existing_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "existing-vpc"
  }
}
```

Import:

```bash
terraform import aws_vpc.existing_vpc vpc-0123456789abcdef0
```

Now Terraform tracks the VPC as:

```text
aws_vpc.existing_vpc
```

You can manage its configuration through Terraform.

### Difference table

| Feature | Data Block | Terraform Import |
|---|---|---|
| Main purpose | Read existing infrastructure | Bring existing infrastructure under Terraform management |
| Adds resource to managed state? | No | Yes |
| Creates infrastructure? | No | No |
| Manages lifecycle? | No, not as a managed resource | Yes, after import and configuration |
| Requires resource configuration? | No resource block for the fetched object | Yes, corresponding resource configuration |
| Can be used to reference an existing VPC? | Yes | Yes |
| Can Terraform update the fetched VPC through that data block? | No | Yes, once imported and configured |

## 20. Real-World Use Cases

### When to use a Data Block

Scenario:

Your company already has a production VPC managed by another team.

Your team needs to deploy EC2 instances inside that VPC.

You do not own the VPC lifecycle.

Use:

```hcl
data "aws_vpc" "production_vpc" {
  id = "vpc-0123456789abcdef0"
}
```

Then reference the VPC ID in your subnet or Security Group resources.

### When to use Terraform Import

Scenario:

Your company created 20 EC2 instances manually using the AWS Console.

Now the organization wants to manage those EC2 instances using Terraform.

You want Terraform to manage their lifecycle instead of leaving them unmanaged.

Use Terraform import to bring each existing instance into Terraform state and create matching configuration.

## 21. Complete Terraform Remote State Workflow

```text
Developer writes Terraform code
             |
             v
      terraform init
             |
             v
       S3 Backend
             |
             v
      terraform plan
             |
             v
     Acquire State Lock
             |
             v
      terraform apply
             |
             v
    Create/Update AWS Resources
             |
             v
      Update State in S3
             |
             v
      Release State Lock
```

## 22. Useful Terraform State Commands

| Command | Purpose |
|---|---|
| `terraform state list` | List resources in state |
| `terraform state show ADDRESS` | Display resource state |
| `terraform state pull` | Download current state to stdout |
| `terraform state mv` | Move a resource address in state |
| `terraform state rm` | Remove a resource from state without destroying the infrastructure |
| `terraform force-unlock LOCK_ID` | Release a stale state lock |
| `terraform refresh` | Legacy refresh command; prefer `terraform plan -refresh-only` |
| `terraform plan -refresh-only` | Preview state refresh changes |
| `terraform apply -refresh-only` | Apply state refresh changes |
| `terraform import ADDRESS ID` | Import an existing resource into state |

## 23. Best Practices for Production

1. Use remote state for team-managed infrastructure.
2. Enable S3 bucket versioning.
3. Enable encryption.
4. Keep S3 Block Public Access enabled.
5. Enable native S3 state locking with `use_lockfile = true`.
6. Use IAM least-privilege permissions.
7. Separate development, staging and production state keys.
8. Avoid multiple independent configurations managing the same resource.
9. Never manually edit the Terraform state JSON.
10. Back up state before performing state migrations.
11. Do not force-unlock while Terraform is actively running.
12. Use code reviews before production applies.
13. Protect state files because they may contain sensitive information.
14. Keep `.terraform/` and local state files out of Git.

## 24. Gitignore for Terraform

```gitignore
# Terraform working directory
.terraform/

# Local state files
*.tfstate
*.tfstate.*

# Lock files
*.tflock

# Terraform variable files (if they contain secrets)
*.tfvars

# Crash logs
crash.log

# Local override files
override.tf
override.tf.json
*_override.tf
*_override.tf.json

# CLI configuration
.terraformrc
terraform.rc
```

Important:

Do not ignore `.terraform.lock.hcl`. Commit this dependency lock file to Git so team members use consistent provider versions.

Also, the S3 backend lock object is not a local `.tflock` file. The Gitignore rule prevents accidentally committing local lock files, not the remote S3 object.

If your `terraform.tfvars` contains only non-sensitive learning values, you may choose to commit it. Do not commit credentials or secrets.

## 25. Interview Questions and Answers

**Q1. What is Terraform state?**

Terraform state stores the mapping between Terraform resource addresses and actual infrastructure resources.

**Q2. Why do we use remote state?**

Remote state provides centralized storage so multiple engineers can work with the same Terraform-managed infrastructure state.

**Q3. Why do we store Terraform state in S3?**

S3 provides durable object storage, versioning, encryption and IAM-based access control.

**Q4. What is state locking?**

State locking prevents multiple Terraform operations from modifying the same state concurrently.

**Q5. What does `use_lockfile = true` do?**

It enables native S3 lock-file-based state locking using a `.tflock` object.

**Q6. What is a stale lock?**

A stale lock is a lock left behind after an interrupted or failed Terraform operation when no active process is holding it.

**Q7. How do you release a stale lock?**

After confirming that no Terraform operation is active, use:

```bash
terraform force-unlock LOCK_ID
```

**Q8. What is Terraform import?**

Terraform import brings an existing infrastructure resource into Terraform's managed state.

**Q9. Does Terraform import create a new EC2 instance?**

No. It imports an already existing EC2 instance into Terraform state.

**Q10. What is the difference between import and a data block?**

A data block reads existing infrastructure without managing its lifecycle. Import brings an existing resource into Terraform-managed state.

**Q11. Does Terraform import generate the resource configuration automatically?**

The traditional CLI import command does not generate a complete configuration. You must write the resource block. Terraform also supports configuration generation using `terraform plan -generate-config-out` with import blocks.

**Q12. What happens if two engineers execute Terraform apply simultaneously?**

The state lock prevents concurrent state modifications through the same backend and workspace. One operation must wait or fail to acquire the lock.

---

## Final Learning Summary

| Topic | Key takeaway |
|---|---|
| Terraform State | Tracks managed infrastructure |
| Local State | Stored on the local machine |
| Remote State | Stored in shared remote storage |
| S3 Backend | Centralized state storage in AWS |
| S3 Versioning | Preserves earlier object versions |
| State Locking | Prevents concurrent state modification |
| `use_lockfile = true` | Enables S3 native lock files |
| `.tflock` | Temporary lock object |
| `force-unlock` | Releases a verified stale lock |
| Terraform Import | Brings existing resources under Terraform management |
| Data Block | Reads existing infrastructure without managing its lifecycle |

**Core concept to remember:**

- Remote state: Where Terraform stores its state.
- State locking: Who is allowed to modify the state at a given time.
- Terraform import: How existing infrastructure becomes Terraform-managed.
- Data block: How Terraform reads infrastructure managed elsewhere.