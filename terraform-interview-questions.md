# Terraform Interview Questions and Answers – Complete DevOps Preparation

**Suggested filename:** `terraform-inrweview-questions.md`

**Purpose:** AWS DevOps Engineer / Cloud Engineer / SRE Interview Preparation

---

# Section 1: Terraform Fundamentals

## 1. What is Terraform?

Terraform is an Infrastructure as Code (IaC) tool developed by HashiCorp. It allows us to provision and manage infrastructure using configuration files.

Instead of manually creating AWS resources through the console, we define infrastructure using HashiCorp Configuration Language (HCL).

For example, Terraform can create:
- EC2 instances
- VPCs and subnets
- Security Groups
- Load Balancers
- IAM roles and policies
- S3 buckets
- RDS databases
- EBS volumes

**Interview answer:**

Terraform is an Infrastructure as Code tool that allows us to define, provision and manage infrastructure through declarative configuration files. It supports multiple cloud providers and helps automate infrastructure deployment consistently.

## 2. What is Infrastructure as Code?

Infrastructure as Code means managing infrastructure through code instead of manually configuring it.

For example:

Without IaC:
- Open AWS Console.
- Create VPC.
- Create subnets.
- Create EC2.
- Configure Security Groups manually.

With IaC:
- Write Terraform configuration.
- Execute `terraform plan`.
- Execute `terraform apply`.
- Terraform provisions the infrastructure.

**Benefits:**
- Automation
- Repeatability
- Version control
- Consistency
- Reduced manual errors
- Easier collaboration
- Infrastructure recovery

## 3. Is Terraform declarative or imperative?

Terraform is primarily declarative.

We describe the desired final infrastructure state, and Terraform determines the operations required to reach that state.

Example:

```hcl
resource "aws_instance" "web" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"
}
```

We tell Terraform what infrastructure should exist, not every individual step to create it.

## 4. What language does Terraform use?

Terraform uses HCL (HashiCorp Configuration Language).

Example:

```hcl
resource "aws_s3_bucket" "example" {
  bucket = "my-terraform-example-bucket"
}
```

HCL is designed to be human-readable and supports expressions, variables, functions, modules and resource definitions.

## 5. Explain Terraform architecture.

Terraform architecture consists of:

1. Terraform CLI/Core
2. Terraform configuration files
3. Terraform state
4. Provider plugins
5. Cloud provider APIs

**Execution flow:**

```text
Developer
   |
   v
Terraform Configuration (.tf)
   |
   v
Terraform CLI / Core
   |
   v
Dependency Graph + State
   |
   v
AWS Provider Plugin
   |
   v
AWS API
   |
   v
AWS Infrastructure
```

Terraform Core reads the configuration, evaluates dependencies and creates an execution plan. The AWS provider communicates with AWS APIs to manage resources.

## 6. What is a Terraform provider?

A provider is a plugin that allows Terraform to communicate with an external platform or service.

Examples:
- AWS provider
- Azure provider
- Google Cloud provider
- Kubernetes provider
- GitHub provider

Example:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"
}
```

**Interview answer:**

The provider acts as a bridge between Terraform and the target platform. It exposes the resources and data sources that Terraform can manage.

## 7. What is the difference between Terraform and AWS CloudFormation?

| Terraform | CloudFormation |
|---|---|
| Developed by HashiCorp | Developed by AWS |
| Supports multiple providers | Primarily AWS |
| Uses HCL | Uses YAML or JSON |
| State management is important | Uses AWS-managed stacks |
| Supports multi-cloud infrastructure | AWS-focused infrastructure |

Terraform is useful when an organization manages infrastructure across multiple platforms.

## 8. What is the difference between Terraform and Ansible?

| Terraform | Ansible |
|---|---|
| Primarily infrastructure provisioning | Configuration management and automation |
| Declarative infrastructure model | Supports procedural task execution and declarative modules |
| Maintains state | Generally agentless and does not use Terraform-style state |
| Creates infrastructure | Configures operating systems and applications |
| Uses HCL | Uses YAML playbooks |

Example:

- Terraform creates an EC2 instance.
- Ansible installs Nginx and configures the application.

They can work together.

## 9. What is idempotency in Terraform?

Idempotency means repeatedly applying the same desired configuration should not continuously create unnecessary changes.

Example:

```bash
terraform apply
terraform apply
```

If the configuration and actual infrastructure are already aligned, the second apply should normally report no changes.

## 10. What are the advantages of Terraform?

- Infrastructure automation.
- Reusable modules.
- Version-controlled infrastructure.
- Multi-cloud support.
- Execution plans before applying changes.
- Dependency management.
- Consistent Dev, QA and Production environments.
- Remote state collaboration.

---

# Section 2: Terraform Installation and Configuration

## 11. What are the steps to configure Terraform on Windows?

1. Download Terraform.
2. Extract the executable.
3. Add the Terraform directory to the system PATH.
4. Open Git Bash or PowerShell.
5. Verify installation.

```bash
terraform version
```

Configure AWS CLI:

```bash
aws configure
```

Verify AWS identity:

```bash
aws sts get-caller-identity
```

## 12. How does Terraform authenticate with AWS?

Terraform AWS provider can use AWS credential sources such as:

- Environment variables.
- AWS shared credentials file.
- AWS CLI profiles.
- IAM roles.
- Instance profiles.
- Web identity credentials.

Example using an AWS profile:

```bash
export AWS_PROFILE=dev
```

On Windows PowerShell:

```powershell
$env:AWS_PROFILE = "dev"
```

Then verify:

```bash
aws sts get-caller-identity
```

**Production recommendation:** Prefer IAM roles, workload identity or other short-lived credentials over long-lived access keys where possible.

## 13. Where are AWS credentials stored locally?

On Windows, AWS CLI commonly uses:

```text
C:\Users\<username>\.aws\credentials
C:\Users\<username>\.aws\config
```

Never hardcode AWS access keys in Terraform files or commit them to GitHub.

## 14. What is the purpose of `.terraform.lock.hcl`?

It records the selected provider versions and their checksums.

It helps ensure consistent provider installation across developers and CI/CD pipelines.

**Important:** Commit `.terraform.lock.hcl` to Git.

---

# Section 3: Terraform Files and Blocks

## 15. What are the commonly used Terraform blocks?

| Block | Purpose |
|---|---|
| `terraform` | Terraform settings and provider requirements |
| `provider` | Configures a provider |
| `resource` | Creates and manages infrastructure |
| `data` | Reads existing infrastructure |
| `variable` | Declares input variables |
| `locals` | Defines local expressions |
| `output` | Exposes values |
| `module` | Calls reusable modules |
| `import` | Declares resources to import into state |
| `moved` | Changes resource addresses safely |

## 16. What is a resource block?

A resource block creates and manages infrastructure.

Example:

```hcl
resource "aws_instance" "web" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "web-server"
  }
}
```

Syntax:

```hcl
resource "RESOURCE_TYPE" "LOCAL_NAME" {
  # Configuration
}
```

Here:
- `aws_instance` is the resource type.
- `web` is the Terraform local resource name.
- `ami` and `instance_type` are resource arguments.

## 17. What is a variable block?

Variables allow us to pass values into Terraform configurations instead of hardcoding them.

`variables.tf`:

```hcl
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}
```

`main.tf`:

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type
}
```

Reference variables using:

```hcl
var.instance_type
```

## 18. What are the different Terraform variable data types?

| Type | Example |
|---|---|
| string | `"t2.micro"` |
| number | `3` |
| bool | `true` |
| list | `["a", "b"]` |
| set | `toset(["a", "b"])` |
| map | `{dev = "t2.micro"}` |
| object | `{name = "web", size = 2}` |
| tuple | `["web", 2, true]` |

## 19. What is `terraform.tfvars`?

It is a variable definition file used to provide values to Terraform input variables.

Example:

```hcl
instance_type = "t2.micro"
instance_name = "dev-server"
```

Run:

```bash
terraform apply
```

Terraform automatically loads `terraform.tfvars`.

You can also provide a custom variable file:

```bash
terraform apply -var-file="dev.tfvars"
```

## 20. What is the difference between variable, local and output?

| Feature | Variable | Local | Output |
|---|---|---|---|
| Purpose | Accept input | Calculate or reuse values | Expose values |
| Reference | `var.name` | `local.name` | `terraform output` |
| Defined using | `variable` | `locals` | `output` |

Example:

```hcl
variable "environment" {
  type = string
}

locals {
  instance_name = "server-${var.environment}"
}

output "server_name" {
  value = local.instance_name
}
```

## 21. What is the precedence of Terraform variables?

From highest to lowest, the commonly used precedence is:

1. Command-line `-var` and `-var-file` arguments; later assignments take precedence for the same variable.
2. Automatically loaded `*.auto.tfvars` and `*.auto.tfvars.json` files, in alphabetical order.
3. `terraform.tfvars` and `terraform.tfvars.json`.
4. Environment variables using `TF_VAR_`.
5. Variable block default values.

Example:

```bash
terraform apply -var="instance_type=t2.small"
```

This overrides a lower-precedence value for `instance_type`.

## 22. What are environment variables in Terraform?

Environment variables can provide Terraform input variables using the `TF_VAR_` prefix.

Example:

```bash
export TF_VAR_instance_type="t2.micro"
```

Terraform reads it as:

```hcl
var.instance_type
```

On PowerShell:

```powershell
$env:TF_VAR_instance_type = "t2.micro"
```

## 23. What is the difference between `terraform.tfvars` and `variables.tf`?

`variables.tf` declares the variables and their types.

`terraform.tfvars` supplies actual values.

Example:

`variables.tf`:

```hcl
variable "region" {
  type = string
}
```

`terraform.tfvars`:

```hcl
region = "us-west-2"
```

---

# Section 4: Terraform Lifecycle Commands

## 24. Explain the Terraform lifecycle commands.

| Command | Purpose |
|---|---|
| `terraform init` | Initializes the working directory |
| `terraform fmt` | Formats Terraform files |
| `terraform validate` | Validates configuration syntax and consistency |
| `terraform plan` | Shows proposed changes |
| `terraform apply` | Applies infrastructure changes |
| `terraform destroy` | Destroys managed infrastructure |
| `terraform show` | Displays state or plan details |
| `terraform output` | Displays root module outputs |
| `terraform state list` | Lists resources in state |

## 25. What happens when we execute `terraform init`?

Terraform initializes the working directory.

It:
- Downloads required providers.
- Initializes configured modules.
- Initializes the backend.
- Creates the `.terraform` working directory.
- Creates or updates `.terraform.lock.hcl` when needed.

## 26. What is the difference between `terraform plan` and `terraform apply`?

`terraform plan` previews proposed changes.

`terraform apply` executes the changes.

Example:

```bash
terraform plan
terraform apply
```

Plan allows us to review the proposed infrastructure changes before applying them.

## 27. What happens if we change the EC2 instance type?

Terraform compares the new configuration with the existing infrastructure.

Depending on the provider's resource behavior and the changed attribute, it may:
- Update the instance.
- Stop and start the instance.
- Replace the instance.

Always check:

```bash
terraform plan
```

Never assume every EC2 instance type change requires replacement.

## 28. What is `terraform fmt`?

It formats Terraform configuration files into standard formatting.

```bash
terraform fmt
terraform fmt -recursive
terraform fmt -check
```

## 29. What is `terraform validate`?

It checks whether Terraform configuration is syntactically valid and internally consistent.

It does not prove that AWS will successfully create the resources.

## 30. What is `terraform destroy`?

It removes resources managed by the current Terraform configuration and state.

```bash
terraform destroy
```

It is important to review the destroy plan before confirming.

## 31. Can we destroy only one resource?

Yes.

Example:

```bash
terraform destroy -target=aws_instance.web
```

Targeting is an exceptional operation. It can leave infrastructure in a partially changed state, so review the plan and follow up with a full plan.

## 32. What is `-target` in Terraform?

`-target` allows us to focus an operation on a particular resource or module.

Example:

```bash
terraform plan -target=aws_instance.web

terraform apply -target=aws_instance.web

terraform destroy -target=aws_instance.web
```

Use it for exceptional recovery or troubleshooting, not as the normal deployment process.

## 33. What is the difference between `terraform refresh` and `terraform plan -refresh-only`?

`terraform plan -refresh-only` previews how the state would be updated based on actual infrastructure.

```bash
terraform plan -refresh-only
```

To apply the state refresh:

```bash
terraform apply -refresh-only
```

The standalone `terraform refresh` command is legacy; prefer the refresh-only workflow.

---

# Section 5: Terraform State Management

## 34. What is Terraform state?

Terraform state stores the mapping between Terraform resource addresses and actual infrastructure resources.

Default file:

```text
terraform.tfstate
```

Example:

```text
Terraform Address              AWS Resource ID
------------------------------------------------
aws_vpc.main                   vpc-123456
aws_subnet.public              subnet-123456
aws_instance.web               i-123456
```

Terraform uses state to understand which real resources it manages.

## 35. Why does Terraform need a state file?

Terraform needs to know:
- Which resources it manages.
- The actual cloud resource IDs.
- Resource attributes.
- Dependencies and resource addresses.

It compares configuration, state and actual infrastructure to determine the required changes.

## 36. What is the difference between local and remote state?

| Local State | Remote State |
|---|---|
| Stored locally | Stored in remote backend |
| Collaboration is difficult | Supports team collaboration |
| Local loss is a risk | Centralized durable storage can be configured |
| Locking depends on backend support | Backend can provide shared locking |

## 37. Why do we use an S3 backend?

An S3 backend stores Terraform state in an S3 bucket.

Benefits:
- Centralized state.
- Durable storage.
- Versioning support.
- Encryption.
- IAM-based access control.
- Team collaboration.

Example:

```hcl
terraform {
  backend "s3" {
    bucket       = "company-terraform-state"
    key          = "dev/terraform.tfstate"
    region       = "us-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
```

## 38. What is Terraform state locking?

State locking prevents multiple Terraform operations from modifying the same state simultaneously when the backend supports locking.

For example:

- Engineer A starts `terraform apply`.
- Engineer B tries to apply changes to the same state.
- The backend lock prevents conflicting state operations.

## 39. What is `use_lockfile = true`?

It enables native S3 lock-file-based state locking.

Terraform creates a temporary lock object associated with the state.

The lock prevents concurrent operations against the same state.

## 40. What is a stale lock?

A stale lock may remain after a Terraform operation is interrupted or fails unexpectedly, even though no active process is using the state.

After verifying no operation is running:

```bash
terraform force-unlock LOCK_ID
```

Never force-unlock a state that is actively being used.

## 41. What is Terraform state drift?

Drift occurs when actual infrastructure changes outside Terraform configuration or Terraform-managed operations.

Example:

Terraform configuration:

```hcl
instance_type = "t2.micro"
```

Someone manually changes the EC2 instance type through AWS Console.

Terraform may detect this difference during refresh and planning.

**How do you handle drift?**

1. Run `terraform plan`.
2. Identify the differences.
3. Decide whether configuration or actual infrastructure should be authoritative.
4. Update configuration or apply the desired changes.
5. Review the resulting plan before applying.

## 42. What happens if the Terraform state file is deleted?

Terraform may lose its mapping between configuration and existing infrastructure.

It may propose creating resources that already exist.

Recovery options include:
- Restoring a state backup.
- Recovering a previous S3 object version.
- Importing existing resources into state.

Do not immediately run `terraform apply` after losing state.

## 43. What is the purpose of `terraform state list`?

It lists the resource addresses stored in the current state.

```bash
terraform state list
```

Example:

```text
aws_vpc.main
aws_subnet.public
aws_instance.web
```

## 44. What is `terraform state show`?

It displays details of a resource recorded in state.

```bash
terraform state show aws_instance.web
```

## 45. What is `terraform state rm`?

It removes a resource address from Terraform state without destroying the actual infrastructure.

```bash
terraform state rm aws_instance.web
```

After removing it from state, Terraform no longer manages that resource through that address.

Use it carefully.

## 46. What is `terraform state mv`?

It moves a resource address within Terraform state.

It is useful when refactoring resource names or moving resources into modules.

Example:

```bash
terraform state mv \
  aws_instance.web \
  module.ec2.aws_instance.web
```

This can prevent Terraform from treating a simple address change as destroying and recreating the resource.

---

# Section 6: Terraform Data Sources and Import

## 47. What is a Terraform data source?

A data source reads information about existing infrastructure without creating or managing that infrastructure's lifecycle.

Example:

```hcl
data "aws_vpc" "existing_vpc" {
  id = "vpc-xxxxxxxxxxxxxxxxx"
}
```

Reference:

```hcl
data.aws_vpc.existing_vpc.id
```

## 48. What is the difference between resource and data?

| Resource | Data |
|---|---|
| Creates or manages infrastructure | Reads existing infrastructure |
| Managed in Terraform state | Stores retrieved data in state |
| Manages resource lifecycle | Does not manage fetched resource lifecycle |
| Example: `resource "aws_vpc"` | Example: `data "aws_vpc"` |

## 49. How do you create a subnet inside an existing VPC?

First retrieve the existing VPC:

```hcl
data "aws_vpc" "existing_vpc" {
  id = "vpc-xxxxxxxxxxxxxxxxx"
}
```

Then create a subnet:

```hcl
resource "aws_subnet" "public" {
  vpc_id     = data.aws_vpc.existing_vpc.id
  cidr_block = "10.0.10.0/24"
}
```

The VPC is reused. Terraform creates only the subnet.

## 50. What is Terraform import?

Terraform import brings an existing infrastructure resource under Terraform management by adding its identity to Terraform state.

Example:

```hcl
resource "aws_vpc" "existing_vpc" {
  cidr_block = "10.0.0.0/16"
}
```

Import command:

```bash
terraform import \
  aws_vpc.existing_vpc \
  vpc-0123456789abcdef0
```

You must write configuration that matches the existing resource.

## 51. What is the difference between import and data source?

| Data Source | Import |
|---|---|
| Reads existing resource information | Brings resource into managed state |
| Does not manage its lifecycle | Allows Terraform to manage lifecycle |
| No corresponding managed resource block required | Requires resource configuration |
| Useful when another team owns infrastructure | Useful when taking ownership of existing infrastructure |

**Interview example:**

If another team owns the production VPC and we only need its ID to create EC2 instances, use a data source.

If our team needs to manage an existing manually created VPC, use Terraform import.

## 52. What is a declarative import block?

Terraform also supports importing resources using an `import` block.

Example:

```hcl
import {
  to = aws_vpc.existing_vpc
  id = "vpc-0123456789abcdef0"
}
```

Then review:

```bash
terraform plan
terraform apply
```

An import block allows import to be part of the Terraform configuration workflow.

---

# Section 7: Terraform Functions and Locals

## 53. What are Terraform functions?

Functions perform operations on values and collections.

They help make Terraform code reusable and reduce hardcoding.

Examples:

| Function | Purpose |
|---|---|
| `length()` | Returns the number of elements |
| `element()` | Returns an element from a list |
| `lookup()` | Gets a map value |
| `merge()` | Combines maps |
| `format()` | Formats strings |
| `toset()` | Converts a value into a set |
| `tomap()` | Converts a value into a map |
| `upper()` | Converts text to uppercase |
| `lower()` | Converts text to lowercase |
| `join()` | Joins strings |
| `split()` | Splits strings |
| `try()` | Returns the first expression that does not produce an error |
| `coalesce()` | Returns the first non-null, non-empty string |
| `file()` | Reads a file |
| `cidrsubnet()` | Calculates a subnet CIDR |

## 54. What is the use of `length()`?

It returns the number of elements in a collection.

Example:

```hcl
variable "subnets_cidr" {
  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]
}

resource "aws_subnet" "public" {
  count      = length(var.subnets_cidr)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.subnets_cidr[count.index]
}
```

`length()` returns `3`, so Terraform creates three subnets.

## 55. What is the use of `element()`?

It retrieves an element from a list using an index.

Example:

```hcl
element(var.subnets_cidr, count.index)
```

Modern alternative when the index is known to be valid:

```hcl
var.subnets_cidr[count.index]
```

## 56. What is `locals` in Terraform?

Locals allow us to define reusable expressions inside a module.

Example:

```hcl
locals {
  common_tags = {
    Environment = "dev"
    ManagedBy   = "Terraform"
  }

  instance_name = "dev-web-server"
}
```

Use:

```hcl
tags = local.common_tags
```

Locals help reduce repeated expressions.

## 57. What is the difference between a function and a local?

A function performs an operation on a value.

A local stores the result of an expression so that it can be reused.

Example:

```hcl
locals {
  subnet_count = length(var.subnets_cidr)
}
```

Here:
- `length()` is a function.
- `subnet_count` is a local value.

## 58. What is `cidrsubnet()`?

It calculates a subnet CIDR from a larger network CIDR.

Example:

```hcl
cidrsubnet("10.0.0.0/16", 8, 1)
```

Result:

```text
10.0.1.0/24
```

It is useful for generating subnet CIDRs consistently.

---

# Section 8: Terraform Loops

## 59. What is `count` in Terraform?

`count` is a meta-argument used to create multiple resource or module instances based on a numeric value.

Example:

```hcl
resource "aws_instance" "server" {
  count         = 3
  ami           = var.ami_id
  instance_type = "t2.micro"

  tags = {
    Name = "server-${count.index + 1}"
  }
}
```

Terraform creates three instances.

## 60. What is `count.index`?

It returns the zero-based index of each instance created using `count`.

Example:

```text
server[0]
server[1]
server[2]
```

## 61. What is `for_each`?

`for_each` creates multiple resource instances from a map or a set of strings.

Example:

```hcl
variable "users" {
  type = set(string)
}

resource "aws_iam_user" "users" {
  for_each = var.users
  name     = each.value
}
```

## 62. What are `each.key` and `each.value`?

For a map:

```hcl
users = {
  user1 = "varun"
  user2 = "devops"
}
```

- `each.key` returns `user1` or `user2`.
- `each.value` returns `varun` or `devops`.

For a set of strings, both represent the current string element.

## 63. What is the difference between count and for_each?

| Count | For Each |
|---|---|
| Uses a number | Uses a map or set of strings |
| Uses `count.index` | Uses `each.key` and `each.value` |
| Numeric resource addresses | Meaningful keyed addresses |
| Good for identical resources | Good for individually identified resources |
| Index changes can affect identity | Stable keys help preserve identity |

**Interview answer:**

I use `count` when I need a fixed number of similar resources. I prefer `for_each` when resources have meaningful names or different configurations because its keys provide more stable resource identity.

## 64. What happens if you remove an element from a count-based list?

The indexes of later elements may change.

Terraform can consequently plan replacements or other changes depending on the resource configuration.

For resources with meaningful individual identities, `for_each` is generally safer.

## 65. What happens if you remove an item from a for_each map?

Terraform plans to destroy the resource associated with the removed key.

Other resources whose keys remain unchanged keep their resource addresses.

## 66. What is the difference between a for expression and for_each?

A `for` expression transforms a collection.

```hcl
locals {
  uppercase_names = [
    for name in var.names : upper(name)
  ]
}
```

`for_each` creates multiple resource instances.

```hcl
resource "aws_iam_user" "users" {
  for_each = toset(var.names)
  name     = each.value
}
```

---

# Section 9: Terraform Modules

## 67. What is a Terraform module?

A module is a collection of Terraform configuration files grouped together for reuse.

The root module is the directory where Terraform commands are executed.

A child module is called from another module.

Modules help:
- Reuse code.
- Standardize infrastructure.
- Reduce duplication.
- Maintain Dev, QA and Production configurations.
- Organize large infrastructure projects.

## 68. What is a root module?

The root module is the Terraform configuration in the working directory where we execute Terraform commands.

Example:

```text
terraform-project/
├── main.tf
├── variables.tf
├── outputs.tf
└── modules/
    └── ec2/
```

## 69. What is a child module?

A child module is a reusable module called by the root module.

Example:

```hcl
module "my_ec2" {
  source        = "./modules/ec2"
  ami_id        = var.ami_id
  instance_type = var.instance_type
}
```

Here, `my_ec2` is the module call name.

## 70. What is the purpose of `source` in a module?

It identifies where Terraform should load the module from.

Examples:

```hcl
source = "./modules/ec2"
```

```hcl
source = "../modules/vpc"
```

Modules can also come from Git repositories or registries.

## 71. How do you pass variables to a module?

Root module:

```hcl
module "ec2" {
  source        = "./modules/ec2"
  ami_id        = var.ami_id
  instance_type = var.instance_type
}
```

Child module:

```hcl
variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}
```

## 72. How do you get outputs from a child module?

Child module:

```hcl
output "instance_id" {
  value = aws_instance.server.id
}
```

Root module:

```hcl
output "instance_id" {
  value = module.ec2.instance_id
}
```

Reference pattern:

```hcl
module.<module_call_name>.<output_name>
```

## 73. How do you use the same module for Dev and Production?

Create separate root modules and reuse the same child module.

Example:

```text
terraform-project/
│
├── modules/
│   └── ec2/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── dev/
│   ├── main.tf
│   ├── variables.tf
│   └── terraform.tfvars
│
└── production/
    ├── main.tf
    ├── variables.tf
    └── terraform.tfvars
```

Dev:

```hcl
module "ec2" {
  source        = "../modules/ec2"
  ami_id        = var.ami_id
  instance_type = "t2.micro"
}
```

Production:

```hcl
module "ec2" {
  source        = "../modules/ec2"
  ami_id        = var.ami_id
  instance_type = "t3.medium"
}
```

Each environment should use its own state.

## 74. Why did Terraform modify my Dev instance when I applied Production tfvars?

Because both configurations were using the same root module and state.

For example:

```bash
terraform apply -var-file="dev.tfvars"
terraform apply -var-file="prod.tfvars"
```

Both commands operate on the same state unless separate state configurations are used.

Terraform therefore attempts to change the existing resources to match the new values.

**Solution:**

Use separate root directories, separate backend state keys or appropriately isolated workspaces.

## 75. What are Terraform workspaces?

Workspaces allow multiple state instances to be associated with the same configuration.

Commands:

```bash
terraform workspace list
terraform workspace new dev
terraform workspace new prod
terraform workspace select dev
terraform workspace show
```

Workspaces separate state, but they do not automatically change resource names or environment-specific configuration.

For stronger production isolation, separate root modules, backend keys and AWS accounts may be more appropriate.

---

# Section 10: AWS VPC and Networking with Terraform

## 76. How do you create a VPC using Terraform?

```hcl
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "terraform-vpc"
  }
}
```

This creates a VPC with CIDR `10.0.0.0/16`.

## 77. What is CIDR?

CIDR stands for Classless Inter-Domain Routing.

It represents an IP network and its prefix length.

Example:

```text
10.0.0.0/16
```

- IPv4 has 32 bits.
- Network prefix: 16 bits.
- Remaining host bits: 16 bits.
- Total addresses: \(2^{16} = 65,536\).

## 78. How many IP addresses are available in a /24 subnet?

A `/24` has:

```text
32 - 24 = 8 host bits
```

Total addresses:

```text
2^8 = 256
```

In an AWS IPv4 subnet, AWS reserves five addresses.

Usable addresses:

```text
256 - 5 = 251
```

## 79. How do you create multiple subnets using Terraform?

```hcl
variable "subnets_cidr" {
  type = list(string)

  default = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]
}

resource "aws_subnet" "public" {
  count = length(var.subnets_cidr)

  vpc_id     = aws_vpc.main.id
  cidr_block = var.subnets_cidr[count.index]

  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}
```

## 80. How do you create an Internet Gateway?

```hcl
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-igw"
  }
}
```

## 81. How do you create a public route table?

```hcl
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}
```

## 82. What makes a subnet public?

A subnet is considered public when its associated route table has a route to an Internet Gateway.

An instance also needs an appropriate public IPv4 address or Elastic IP and network rules to communicate directly with the internet.

**Important:** Setting:

```hcl
map_public_ip_on_launch = true
```

does not independently make a subnet public.

## 83. What is the difference between public and private subnets?

| Public subnet | Private subnet |
|---|---|
| Has a route to Internet Gateway | No direct Internet Gateway route |
| Can host internet-facing resources | Commonly hosts internal resources |
| Can assign public IPs to instances | Usually uses private IPs |
| Can host public load balancers | Can host application and database tiers |

## 84. What is a NAT Gateway?

A NAT Gateway allows resources in private subnets to initiate outbound IPv4 internet connections without allowing unsolicited inbound internet connections to those private resources.

Typical architecture:

```text
Internet
   |
   v
Internet Gateway
   |
   v
Public Subnet
   |
   v
NAT Gateway
   |
   v
Private Route Table
   |
   v
Private EC2
```

## 85. How do you retrieve an existing VPC using Terraform?

```hcl
data "aws_vpc" "existing_vpc" {
  id = "vpc-xxxxxxxxxxxxxxxxx"
}
```

Reference:

```hcl
data.aws_vpc.existing_vpc.id
```

You can use the existing VPC ID to create subnets, Security Groups and EC2 instances.

## 86. How do you create a Security Group?

```hcl
resource "aws_security_group" "web_sg" {
  name   = "web-security-group"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

Security Groups are stateful virtual firewalls associated with supported AWS resources.

**Production note:** Restrict inbound access to only the required source addresses and ports.

---

# Section 11: EC2 and EBS with Terraform

## 87. How do you create an EC2 instance?

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "terraform-web-server"
  }
}
```

## 88. How do you attach an existing Security Group to EC2?

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.web_sg.id
  ]
}
```

## 89. What is an EBS volume?

Amazon EBS is block-level storage used with EC2 instances.

It provides persistent storage independent of the lifecycle of an individual EC2 instance, subject to volume and attachment configuration.

## 90. How do you create an EBS volume?

```hcl
resource "aws_ebs_volume" "data" {
  availability_zone = "us-west-2a"
  size              = 10
  type              = "gp3"

  tags = {
    Name = "terraform-data-volume"
  }
}
```

## 91. How do you attach an EBS volume to EC2?

```hcl
resource "aws_volume_attachment" "data_attachment" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.data.id
  instance_id = aws_instance.web.id
}
```

The EBS volume and EC2 instance must be in the same Availability Zone.

## 92. Does Terraform automatically format and mount an EBS volume?

No.

Terraform creates the volume and attaches it to EC2. Filesystem creation and mounting are operating-system tasks.

Example Linux commands:

```bash
lsblk

sudo mkfs -t ext4 /dev/nvme1n1

sudo mkdir -p /data

sudo mount /dev/nvme1n1 /data

df -h
```

**Warning:** Never run `mkfs` against a disk containing data. Confirm the correct device first.

For persistent mounting, retrieve the filesystem UUID:

```bash
sudo blkid /dev/nvme1n1
```

Then add the UUID to `/etc/fstab`.

## 93. Why do we use `aws_volume_attachment`?

It attaches an EBS volume to an EC2 instance.

The attachment configuration references both the EBS volume ID and EC2 instance ID.

## 94. What happens if the EBS volume and EC2 are in different Availability Zones?

The attachment fails because an EBS volume must be attached to an EC2 instance in the same Availability Zone.

Always ensure the volume and instance use the same AZ.

---

# Section 12: Terraform Dependencies and Execution

## 95. How does Terraform understand resource dependencies?

Terraform automatically identifies dependencies through references.

Example:

```hcl
resource "aws_subnet" "public" {
  vpc_id = aws_vpc.main.id
}
```

The subnet depends on the VPC.

Terraform creates the VPC before creating the subnet.

## 96. What is `depends_on`?

`depends_on` explicitly declares a dependency when Terraform cannot infer the required relationship from normal references.

Example:

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = "t2.micro"

  depends_on = [
    aws_iam_role_policy_attachment.example
  ]
}
```

Use it only when an implicit dependency is insufficient.

## 97. What is Terraform's dependency graph?

Terraform builds a graph of resources and dependencies to determine which operations can happen first and which can happen in parallel.

Example:

```text
VPC
 |
 +------> Subnet
 |
 +------> Security Group
             |
             v
          EC2 Instance
```

## 98. Can Terraform create multiple resources in parallel?

Yes.

Terraform can perform independent operations in parallel, subject to dependency relationships and configured parallelism.

## 99. What is the difference between `resource` references and `depends_on`?

A resource reference uses an output or attribute from another resource and automatically establishes a dependency.

`depends_on` explicitly declares a dependency, including cases where there is no direct value reference.

---

# Section 13: Provisioners and Scripts

## 100. Can Terraform execute shell scripts?

Yes. Terraform supports provisioners such as:

- `local-exec`
- `remote-exec`
- `file`

Example:

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = "t2.micro"

  provisioner "local-exec" {
    command = "echo EC2 created"
  }
}
```

## 101. What is `local-exec`?

It executes a command on the machine running Terraform.

Example:

```hcl
provisioner "local-exec" {
  command = "echo Terraform completed"
}
```

## 102. What is `remote-exec`?

It executes commands on a remote machine, commonly after Terraform has provisioned it and configured the connection.

It requires appropriate network access and authentication.

## 103. Should we use provisioners for application configuration?

Provisioners should generally be a last resort.

Preferred alternatives include:
- EC2 user data and cloud-init.
- Ansible.
- Configuration management tools.
- CI/CD pipelines.
- Application deployment systems.

Terraform is primarily intended to provision infrastructure rather than act as a full configuration management tool.

## 104. How do you call an external script from Terraform?

Example:

```hcl
resource "terraform_data" "setup" {
  provisioner "local-exec" {
    command = "bash setup.sh"
  }
}
```

Provisioner execution should be designed carefully because it is not automatically equivalent to a continuously reconciled configuration-management workflow.

---

# Section 14: Git and Terraform Best Practices

## 105. Which Terraform files should be committed to Git?

Commonly commit:

```text
main.tf
provider.tf
variables.tf
outputs.tf
terraform.tfvars.example
.terraform.lock.hcl
modules/
```

Do not commit:
- Terraform state files.
- Sensitive variable files.
- AWS credentials.
- Private SSH keys.
- Sensitive plan files.
- The `.terraform/` working directory.

## 106. Why should we not commit `terraform.tfstate`?

State can contain sensitive information and infrastructure details.

It should be protected and stored in an appropriately secured backend.

## 107. What is the purpose of `.gitignore` in Terraform?

It prevents sensitive or generated files from being committed.

Example:

```gitignore
.terraform/

*.tfstate
*.tfstate.*

*.tfplan

*.tflock

terraform.tfvars
*.auto.tfvars

crash.log
```

Do not ignore `.terraform.lock.hcl`.

If a variable file contains only safe example values, it can be committed selectively.

## 108. What are Terraform production best practices?

1. Use reusable modules.
2. Use remote state.
3. Enable state locking.
4. Enable S3 versioning.
5. Enable encryption.
6. Apply least-privilege IAM permissions.
7. Separate Dev, QA and Production states.
8. Review plans before applying.
9. Use Git and pull requests.
10. Avoid hardcoding secrets.
11. Protect state files.
12. Pin provider versions.
13. Commit `.terraform.lock.hcl`.
14. Use CI/CD pipelines for controlled deployments.
15. Avoid unnecessary provisioners.
16. Use `for_each` for stable named resources.
17. Use separate AWS accounts for stronger environment isolation where appropriate.

---

# Section 15: Practical Troubleshooting Questions

## 109. Terraform command not found. What will you do?

Possible cause:
- Terraform is not installed.
- Terraform executable directory is missing from PATH.

Solution:

```bash
terraform version
```

Check PATH and add the Terraform installation directory.

Restart the terminal after changing PATH.

## 110. Terraform returns AWS AccessDenied. What will you check?

1. Which AWS identity is Terraform using?
2. Is the correct profile selected?
3. Does the identity have the required IAM permissions?
4. Are there permission boundaries or SCP restrictions?
5. Are resource policies blocking the operation?

Verify identity:

```bash
aws sts get-caller-identity
```

## 111. Terraform says a resource already exists. What will you do?

First check whether the resource exists in AWS and whether it is already tracked in Terraform state.

Options:
- Use a unique resource name if creating a new resource.
- Use a data source if the resource only needs to be read.
- Import it if Terraform should manage it.

Never blindly delete an existing production resource to resolve a name conflict.

## 112. Terraform says there is a CIDR overlap. What will you check?

- VPC CIDR.
- Existing subnet CIDRs.
- New subnet CIDR.
- Whether the new CIDR belongs to the VPC.
- Whether another subnet already uses the same address range.

Subnets in the same VPC must have non-overlapping CIDR ranges.

## 113. Terraform says `InvalidVolume.ZoneMismatch`. Why?

The EC2 instance and EBS volume are in different Availability Zones.

Use the same Availability Zone for both.

## 114. Why is `terraform output` showing no outputs?

The root module may not define output blocks.

Example:

```hcl
output "instance_id" {
  value = module.ec2.instance_id
}
```

A child module output is not automatically exposed as a root module output.

The root module must re-export it.

## 115. Why is Terraform planning to replace an EC2 instance?

Possible reasons:
- An immutable argument changed.
- The AMI changed.
- A replacement-required configuration attribute changed.
- Resource identity changed.

Check the plan carefully for the replacement indicator.

Do not apply replacement changes in production without understanding the impact.

## 116. What will you do if someone manually changes AWS infrastructure?

Run:

```bash
terraform plan
```

Review the drift and decide whether to:
- Update Terraform configuration to match the approved change.
- Revert the manual change through Terraform.
- Import a resource if it is not currently managed.

Avoid making competing changes outside Terraform.

---

# Section 16: Real-World Scenario-Based Questions

## 117. Your company has Dev and Production environments. How will you manage them?

I would create reusable modules for common infrastructure such as VPC, EC2, Security Groups and Load Balancers.

Then I would create separate root configurations for Dev and Production.

Each environment would have:
- Its own variables.
- Its own resource configuration.
- Its own state key or backend.
- Appropriate IAM permissions.
- Environment-specific instance sizes and network settings.

This avoids accidentally modifying Production when applying Dev configuration.

## 118. Two engineers are running Terraform apply simultaneously. What happens?

If both are operating against the same supported remote backend and state, state locking prevents concurrent state modifications.

One operation acquires the lock while the other waits or fails to acquire it.

If they use different states, the lock does not automatically coordinate changes between those states.

## 119. You created an EC2 instance manually. How will you manage it using Terraform?

I would:

1. Identify the existing EC2 instance.
2. Write the matching `aws_instance` resource configuration.
3. Import the instance into Terraform state.
4. Run `terraform plan`.
5. Reconcile differences between configuration and actual infrastructure.
6. Continue managing it through Terraform.

Example:

```bash
terraform import aws_instance.web i-0123456789abcdef0
```

## 120. Another team owns the VPC. Your team needs to create EC2 instances inside it. What will you do?

I would use a VPC data source to retrieve the existing VPC.

```hcl
data "aws_vpc" "existing" {
  id = var.vpc_id
}
```

Then use the retrieved VPC ID when creating the required subnet or Security Group.

This allows us to reuse existing infrastructure without taking ownership of the VPC lifecycle.

## 121. You need to create 20 EC2 instances with different configurations. What will you use?

I would use `for_each` with a map of objects.

Example:

```hcl
variable "instances" {
  type = map(object({
    instance_type = string
    instance_name = string
  }))
}

resource "aws_instance" "servers" {
  for_each = var.instances

  ami           = var.ami_id
  instance_type = each.value.instance_type

  tags = {
    Name = each.value.instance_name
  }
}
```

This allows each instance to have a meaningful key and individual configuration.

## 122. You need to create five identical EC2 instances. What will you use?

I would use `count`.

```hcl
resource "aws_instance" "servers" {
  count         = 5
  ami           = var.ami_id
  instance_type = "t2.micro"
}
```

## 123. Your Terraform state file is lost. How will you recover?

First, I would stop Terraform operations to avoid creating duplicate resources.

Then:
1. Check state backups.
2. Check S3 version history if remote state was used.
3. Restore the correct state if available.
4. If recovery is impossible, identify existing resources and import them.
5. Run a plan and verify the resource mapping.

## 124. Your EC2 instance has a public IP but cannot connect to the internet. What will you check?

I would check:

1. Is the subnet associated with a route table?
2. Does the route table have a default route to an Internet Gateway?
3. Is the Internet Gateway attached to the VPC?
4. Does the EC2 instance have a public IP?
5. Does the Security Group allow required traffic?
6. Do Network ACLs allow the traffic and return traffic?
7. Is the operating system service running?

A public IP alone does not guarantee internet connectivity.

## 125. How would you design a reusable VPC module?

I would create a VPC module with input variables for:

- VPC CIDR.
- Public subnet CIDRs.
- Private subnet CIDRs.
- Availability Zones.
- Environment name.
- Common tags.

The module would create:
- VPC.
- Public and private subnets.
- Internet Gateway.
- Route tables.
- Route table associations.
- NAT Gateway if required.

I would expose important outputs such as VPC ID, subnet IDs and route table IDs.

## 126. How would you prevent accidental Production destruction?

I would use multiple protections:

- Separate Production state.
- Separate AWS account where possible.
- Least-privilege IAM permissions.
- CI/CD approval gates.
- Pull request reviews.
- Plan review before apply.
- Terraform lifecycle protection where appropriate.

Example:

```hcl
lifecycle {
  prevent_destroy = true
}
```

This blocks Terraform plans that would destroy the protected resource while the lifecycle rule remains configured.

It is not a replacement for backups, permissions or deployment controls.

## 127. How would you manage secrets in Terraform?

I would avoid hardcoding secrets in `.tf` files or Git repositories.

I would use:
- IAM roles and temporary credentials.
- AWS Secrets Manager or Systems Manager Parameter Store.
- Sensitive Terraform variables where needed.
- Encrypted and access-controlled state storage.

Important: Marking a value `sensitive = true` hides it in many CLI displays but does not guarantee it is absent from Terraform state.

## 128. How would you automate Terraform deployments in a DevOps pipeline?

Typical workflow:

```text
Developer pushes code
        |
        v
GitHub Repository
        |
        v
CI/CD Pipeline
        |
        v
terraform fmt -check
        |
        v
terraform init
        |
        v
terraform validate
        |
        v
terraform plan
        |
        v
Approval
        |
        v
terraform apply
        |
        v
Infrastructure Verification
```

For Production, I would add:
- Pull request review.
- Plan artifact review.
- Manual approval.
- Role-based AWS authentication.
- State locking.
- Deployment logs and audit trails.

---

# Section 17: Important Terraform Command Cheat Sheet

| Command | Explanation |
|---|---|
| `terraform version` | Check Terraform version |
| `terraform init` | Initialize Terraform |
| `terraform init -upgrade` | Upgrade provider/module selections where permitted |
| `terraform fmt` | Format configuration |
| `terraform fmt -recursive` | Format nested directories |
| `terraform validate` | Validate configuration |
| `terraform plan` | Preview changes |
| `terraform apply` | Apply changes |
| `terraform apply -auto-approve` | Apply without interactive approval |
| `terraform destroy` | Destroy managed resources |
| `terraform output` | Display outputs |
| `terraform show` | Display state or plan |
| `terraform state list` | List state resources |
| `terraform state show ADDRESS` | Show a resource in state |
| `terraform state mv` | Move resource address |
| `terraform state rm` | Remove address from state |
| `terraform import ADDRESS ID` | Import existing resource |
| `terraform plan -refresh-only` | Preview state refresh |
| `terraform workspace list` | List workspaces |
| `terraform workspace new dev` | Create workspace |
| `terraform workspace select dev` | Select workspace |
| `terraform providers` | Show provider requirements |
| `terraform graph` | Generate dependency graph |

---

# Section 18: Interview Preparation – Quick Revision

Before attending an interview, make sure you can explain these concepts without reading notes.

| Priority | Topic | What you must explain |
|---|---|---|
| High | Terraform fundamentals | IaC, declarative, architecture |
| High | Provider | How Terraform communicates with AWS |
| High | State | Why state is required |
| High | Remote state | S3 backend and locking |
| High | Variables | Variables, locals, outputs and precedence |
| High | Data vs Resource | Read existing vs manage lifecycle |
| High | Import | Bringing existing resources into state |
| High | Count vs for_each | Resource identity and use cases |
| High | Modules | Root, child, input and output |
| High | Dev/Prod | Separate configuration and state |
| High | Dependency graph | References and `depends_on` |
| High | VPC practical | VPC, subnet, IGW, route table, NAT |
| High | EC2/EBS | Create, attach, format and mount |
| Medium | Functions | length, element, lookup, merge, cidrsubnet |
| Medium | Workspaces | Separate state instances |
| Medium | Provisioners | local-exec, remote-exec and alternatives |
| Medium | Drift | Detect and reconcile manual changes |
| Medium | Git | State protection and lock file |
| Medium | Troubleshooting | AccessDenied, CIDR overlap, AZ mismatch |

---

# Section 19: How to Explain Your Terraform Practical in an Interview

**Question: Tell me about your Terraform hands-on experience.**

Suggested answer:

"I have been practising Terraform to provision AWS infrastructure using Infrastructure as Code.

I started with Terraform fundamentals, provider configuration, variables, outputs and the Terraform lifecycle.

I have worked on AWS VPC creation, public and private subnets, Internet Gateway, route tables and Security Groups.

I also practised launching EC2 instances, creating EBS volumes and attaching them to EC2 instances.

I have used Terraform data sources to retrieve existing VPC information and reuse it while creating new subnets, Security Groups and EC2 instances.

I have practised `count` and `for_each` to create multiple resources, and created reusable modules for infrastructure.

I have also studied Terraform state management, S3 remote backend, state locking, import, workspaces and environment separation.

My focus is to write reusable Terraform code, understand the execution plan and manage infrastructure safely across different environments."

---

# Section 20: Final Interview Readiness Checklist

Use this checklist to track your preparation.

- [ ] Explain Terraform architecture without notes.
- [ ] Explain Terraform lifecycle commands.
- [ ] Create an EC2 instance using Terraform.
- [ ] Create a VPC with public and private subnets.
- [ ] Configure Internet Gateway and route tables.
- [ ] Create and attach Security Groups.
- [ ] Create and attach EBS volumes.
- [ ] Explain Linux filesystem formatting and mounting.
- [ ] Explain variables, locals and outputs.
- [ ] Explain variable precedence.
- [ ] Use Terraform functions.
- [ ] Create multiple resources using `count`.
- [ ] Create multiple resources using `for_each`.
- [ ] Build and call reusable modules.
- [ ] Separate Dev and Production state.
- [ ] Explain Terraform data sources.
- [ ] Import existing AWS resources.
- [ ] Configure an S3 remote backend.
- [ ] Explain state locking and stale lock recovery.
- [ ] Explain state drift and recovery.
- [ ] Explain provisioners and alternatives.
- [ ] Troubleshoot common Terraform errors.
- [ ] Explain a Terraform CI/CD pipeline.
- [ ] Explain your practical projects confidently.

---

## Final advice

Do not memorise answers word for word. Understand the concept, explain why it is needed, and give one practical AWS example.

For a DevOps interview, be especially strong in:

1. Terraform state and remote backend.
2. Modules and Dev/Production separation.
3. `count` versus `for_each`.
4. Data source versus resource versus import.
5. VPC, subnet and routing automation.
6. Terraform troubleshooting.
7. CI/CD integration and production safety.

**Your interview goal:** Be able to explain a concept, write a small Terraform example, describe what happens during `terraform plan` and `terraform apply`, and troubleshoot a realistic failure.