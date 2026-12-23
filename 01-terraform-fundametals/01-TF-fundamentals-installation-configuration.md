# Terraform – Session 1: Fundamentals, Architecture & Lifecycle

## 1. What is Terraform?

Terraform is an **Infrastructure as Code (IaC)** tool developed by HashiCorp.

It allows us to create, manage, update and delete infrastructure using configuration files instead of manually creating resources through cloud-provider consoles.

Terraform uses a declarative configuration language called **HCL (HashiCorp Configuration Language)**.

### Why do we need Terraform?

Consider creating infrastructure manually in AWS:

1. Open AWS Console.
2. Create a VPC.
3. Create public and private subnets.
4. Create an Internet Gateway.
5. Create route tables.
6. Create EC2 instances.
7. Configure security groups.
8. Create EBS volumes.

This process takes time and can lead to human errors.

Using Terraform, we describe the required infrastructure in `.tf` files and Terraform provisions it through AWS APIs.

### Benefits of Terraform

- Infrastructure automation.
- Repeatable infrastructure deployment.
- Version control using Git.
- Consistent environments.
- Infrastructure can be reused.
- Supports multiple cloud providers.
- Tracks infrastructure using a state file.
- Helps manage infrastructure changes.

### Terraform use cases

- Creating AWS EC2 instances.
- Creating VPCs and subnets.
- Creating S3 buckets.
- Creating EBS volumes.
- Creating RDS databases.
- Configuring load balancers.
- Creating IAM roles and policies.
- Managing infrastructure across multiple environments.

---

## 2. What is Infrastructure as Code (IaC)?

Infrastructure as Code means managing and provisioning infrastructure through code instead of manually configuring it.

### Traditional infrastructure vs IaC

| Traditional approach | Infrastructure as Code |
|---|---|
| Manual resource creation | Automated resource creation |
| Console-based configuration | Code-based configuration |
| Difficult to reproduce | Repeatable deployment |
| More manual errors | Consistent configuration |
| Harder to track changes | Version control with Git |

Example:

Instead of manually creating an EC2 instance through AWS Console, we define the instance in Terraform:

```hcl
resource "aws_instance" "example" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t3.micro"

  tags = {
    Name = "Terraform-EC2"
  }
}
```

Terraform reads this configuration and creates the EC2 instance through AWS APIs when we run `terraform apply`.

---

## 3. Terraform Architecture

Terraform follows a client-side execution architecture.

Terraform runs on the machine where we execute its commands. It communicates with cloud providers through provider plugins and their APIs.

### Main components

1. Terraform CLI
2. Terraform Core
3. Terraform Configuration Files
4. Terraform Providers
5. Terraform State File
6. Cloud Provider APIs

### Architecture flow

```text
                 USER
                   |
                   v
             Terraform CLI
                   |
                   v
             Terraform Core
                   |
          ---------------------
          |         |         |
          v         v         v
       Config     State    Dependency
       Files      File       Graph
          |         |         |
          ---------------------
                   |
                   v
            AWS Provider
                   |
                   v
                AWS APIs
                   |
                   v
           AWS Infrastructure
                   |
          ---------------------
          |         |         |
          v         v         v
         EC2       S3        VPC
```

### 3.1 Terraform CLI

CLI stands for Command Line Interface.

It allows users to interact with Terraform through terminal commands.

Examples:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
terraform destroy
```

### 3.2 Terraform Core

Terraform Core is responsible for:

- Reading Terraform configuration files.
- Understanding the desired infrastructure.
- Building the dependency graph.
- Comparing configuration with the state.
- Generating execution plans.
- Coordinating resource creation, updates and deletion.

### 3.3 Terraform Configuration Files

These files define the infrastructure we want to create.

Terraform configuration files normally use the `.tf` extension.

Examples:

```text
main.tf
provider.tf
variables.tf
outputs.tf
```

### 3.4 Terraform Providers

Providers are plugins that allow Terraform to communicate with external platforms and services.

Examples:

- AWS Provider
- Azure Provider
- Google Cloud Provider
- Kubernetes Provider
- GitHub Provider

For AWS, the AWS provider communicates with AWS APIs to manage AWS resources.

### 3.5 Terraform State File

Terraform maintains the current known mapping between resources in the configuration and real infrastructure.

The default local state file is:

```text
terraform.tfstate
```

Why is the state file required?

- Tracks resources managed by Terraform.
- Stores resource identifiers and attributes.
- Helps Terraform determine what needs to change.
- Helps calculate infrastructure differences.

**Important:** State files can contain sensitive information. Do not commit them to public Git repositories.

### 3.6 Cloud Provider APIs

Terraform does not directly create AWS infrastructure.

The AWS provider communicates with AWS APIs, and AWS performs the actual infrastructure operations.

Example:

Terraform configuration → AWS Provider → AWS API → EC2 instance created.

---

## 4. Terraform Installation and Configuration

Terraform must be installed on the machine where we want to execute Terraform commands.

### Step 1: Download Terraform

Official download page:

https://developer.hashicorp.com/terraform/install

Download the Windows version and extract the executable.

Example:

```text
C:\terraform\terraform.exe
```

### Step 2: Configure Environment Variables

Add the Terraform installation directory to the Windows System or User PATH.

Example:

```text
C:\terraform
```

This allows Terraform commands to run from different directories without specifying the full executable path.

### Step 3: Verify Terraform Installation

Open PowerShell or Git Bash:

```bash
terraform version
```

Expected output:

```text
Terraform v1.x.x
```

### Step 4: Create a Terraform Project Directory

Example:

```text
E:\sudharsan-mentor\Terraform-study-notes
```

Navigate to the directory:

```bash
cd /e/sudharsan-mentor/Terraform-study-notes
```

### Step 5: Create a Terraform File

```bash
touch main.tf
```

Or create the file using IntelliJ.

### Step 6: Configure AWS Credentials

Terraform needs AWS credentials to authenticate with AWS.

Configure the AWS CLI:

```bash
aws configure
```

It asks for:

- AWS Access Key ID
- AWS Secret Access Key
- Default region
- Default output format

AWS CLI normally stores credentials in:

```text
~/.aws/credentials
```

And configuration in:

```text
~/.aws/config
```

On Windows, `~` refers to the current Windows user's home directory.

### Verify AWS Authentication

```bash
aws sts get-caller-identity
```

This command verifies which AWS identity the CLI is using.

### Important AWS credential practices

- Never hardcode AWS access keys inside Terraform files.
- Never push AWS credentials to GitHub.
- Prefer IAM roles for workloads running on AWS.
- Use AWS profiles for multiple accounts or environments.
- Use AWS IAM Identity Center/SSO where appropriate.

---

## 5. AWS Provider Configuration

A Terraform provider is a plugin that allows Terraform to interact with AWS.

The AWS provider uses AWS APIs to create and manage AWS resources.

### Example: provider.tf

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

The version constraint is an example. Select a provider version compatible with your project.

### Explanation

**terraform block**

Defines Terraform-level requirements, including required providers.

**required_providers**

Specifies which provider plugins Terraform needs.

**source**

```hcl
source = "hashicorp/aws"
```

Specifies the AWS provider maintained by HashiCorp in the Terraform Registry.

**version**

```hcl
version = "~> 6.0"
```

Specifies the acceptable provider version range.

**provider block**

```hcl
provider "aws" {
  region = "us-west-2"
}
```

Configures the AWS provider and specifies the default AWS region.

### How does Terraform authenticate with AWS?

Terraform AWS provider can use the standard AWS credential provider chain.

Common credential sources include:

- Environment variables.
- Shared AWS credentials file.
- AWS configuration profiles.
- IAM roles attached to EC2 instances.
- Other supported AWS identity mechanisms.

Example using an AWS profile:

```hcl
provider "aws" {
  region  = "us-west-2"
  profile = "dev"
}
```

The `dev` profile must exist in your AWS CLI configuration.

Alternatively, set the profile in your terminal:

```bash
export AWS_PROFILE=dev
```

On Windows PowerShell:

```powershell
$env:AWS_PROFILE = "dev"
```

Verify:

```bash
aws sts get-caller-identity
```

**Best practice:** Do not store AWS secret keys directly in provider configuration.

---

## 6. Terraform Configuration Language (HCL)

Terraform uses HCL to describe infrastructure.

Basic resource syntax:

```hcl
resource "RESOURCE_TYPE" "RESOURCE_NAME" {
  argument = "value"
}
```

Example:

```hcl
resource "aws_instance" "my_ec2" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t3.micro"

  tags = {
    Name = "My-EC2"
  }
}
```

Explanation:

- `resource`: Declares an infrastructure resource.
- `aws_instance`: AWS resource type.
- `my_ec2`: Terraform resource label.
- `ami`: AMI ID.
- `instance_type`: EC2 instance type.
- `tags`: Resource metadata.

Terraform resource references can connect resources:

```hcl
resource "aws_ebs_volume" "example" {
  availability_zone = "us-west-2a"
  size              = 5
}

resource "aws_volume_attachment" "example" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.example.id
  instance_id = aws_instance.my_ec2.id
}
```

Terraform uses these references to understand dependencies.

---

## 7. Terraform Lifecycle / Workflow Commands

Terraform lifecycle commands help us initialize, format, validate, plan, create, manage and destroy infrastructure.

### 7.1 terraform init

Initializes the Terraform working directory.

```bash
terraform init
```

What happens?

- Initializes the working directory.
- Downloads required provider plugins.
- Initializes configured modules.
- Creates the `.terraform` directory.
- Creates or updates `.terraform.lock.hcl` to record selected provider versions and checksums.

When to use:

- First time setting up a Terraform project.
- When adding or changing providers.
- When adding modules.
- When provider requirements change.

### 7.2 terraform fmt

Formats Terraform configuration files.

```bash
terraform fmt
```

It automatically formats `.tf` files in the current directory.

Other options:

```bash
terraform fmt -recursive
```

Formats Terraform files in the current directory and its subdirectories.

```bash
terraform fmt -check
```

Checks whether files are formatted without changing them.

**Important:** `fmt` does not create or modify AWS infrastructure.

### 7.3 terraform validate

Checks whether the Terraform configuration is syntactically valid and internally consistent.

```bash
terraform validate
```

It can identify:

- Invalid HCL syntax.
- Unsupported arguments.
- Missing required arguments.
- Invalid resource references.

It does not verify that AWS will successfully create the resources.

### 7.4 terraform plan

Creates an execution plan.

```bash
terraform plan
```

Terraform compares the desired configuration with its current state and refreshes information from the provider as part of planning.

It shows the proposed infrastructure changes.

Common symbols:

| Symbol | Meaning |
|---|---|
| `+` | Create resource |
| `-` | Destroy resource |
| `~` | Update resource in place |
| `-/+` | Destroy and recreate resource |

Example:

```bash
terraform plan -out=tfplan
```

Saves the generated plan to a file.

### 7.5 terraform apply

Executes the planned changes and provisions infrastructure.

```bash
terraform apply
```

Terraform normally displays a plan and asks for confirmation.

To apply a previously saved plan:

```bash
terraform apply tfplan
```

### 7.6 terraform show

Displays the current state or a saved plan in a human-readable format.

```bash
terraform show
```

### 7.7 terraform output

Displays configured Terraform outputs.

```bash
terraform output
```

Example output definition:

```hcl
output "instance_id" {
  value = aws_instance.my_ec2.id
}
```

### 7.8 terraform state list

Lists resources currently tracked in the Terraform state.

```bash
terraform state list
```

Example:

```text
aws_instance.my_ec2
aws_ebs_volume.example
aws_volume_attachment.example
```

### 7.9 terraform destroy

Destroys infrastructure managed by the current Terraform configuration and state.

```bash
terraform destroy
```

Terraform shows the proposed destruction and asks for confirmation.

**Warning:** This can delete real AWS resources and associated data. Review the plan carefully before confirming.

### 7.10 terraform refresh

The standalone `terraform refresh` command is deprecated.

Use:

```bash
terraform plan
```

or:

```bash
terraform apply
```

These commands refresh remote resource information as part of their normal workflow.

---

## 8. Terraform Project Structure

Terraform can use multiple `.tf` files in the same directory.

Example:

```text
terraform-ec2-ebs/
│
├── provider.tf
├── instance.tf
├── create-ebs.tf
├── attach.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars
└── .gitignore
```

Terraform automatically loads all `.tf` files in the current root module directory.

You do not need to import one `.tf` file into another.

### What each file contains

| File | Purpose |
|---|---|
| provider.tf | Provider and Terraform requirements |
| instance.tf | EC2 resource |
| create-ebs.tf | EBS volume resource |
| attach.tf | EBS attachment resource |
| variables.tf | Input variable declarations |
| outputs.tf | Output declarations |
| terraform.tfvars | Variable values |
| .gitignore | Files Git should ignore |

---

## 9. Terraform Important Files and Directories

| File / Directory | Purpose |
|---|---|
| `.tf` | Terraform configuration |
| `.terraform/` | Downloaded providers and initialized module data |
| `.terraform.lock.hcl` | Records selected provider versions and checksums |
| `terraform.tfstate` | Local Terraform state |
| `terraform.tfstate.backup` | Backup of the previous local state in applicable operations |
| `terraform.tfvars` | Variable values |
| `tfplan` | Saved execution plan, if generated |

### Recommended .gitignore

```gitignore
.terraform/

*.tfstate
*.tfstate.*
*.tfplan

terraform.tfvars
*.auto.tfvars

crash.log
```

Review which variable files contain secrets before ignoring or sharing them. Do not commit secrets or sensitive state files.

The provider lock file `.terraform.lock.hcl` should normally be committed to Git so the team uses consistent provider selections.

---

## 10. Complete Terraform Workflow

Typical workflow:

```text
1. Write Terraform configuration
          |
          v
2. terraform init
          |
          v
3. terraform fmt
          |
          v
4. terraform validate
          |
          v
5. terraform plan
          |
          v
6. Review proposed changes
          |
          v
7. terraform apply
          |
          v
8. Verify resources in AWS
          |
          v
9. terraform destroy (when required)
```

### Quick command reference

| Command | Purpose |
|---|---|
| `terraform version` | Check Terraform version |
| `terraform init` | Initialize project |
| `terraform fmt` | Format code |
| `terraform fmt -recursive` | Format nested directories |
| `terraform validate` | Validate configuration |
| `terraform plan` | Preview changes |
| `terraform apply` | Apply changes |
| `terraform show` | Display state or plan |
| `terraform output` | Display outputs |
| `terraform state list` | List tracked resources |
| `terraform destroy` | Destroy managed infrastructure |

---

## 11. Interview Questions and Answers

### Q1. What is Terraform?

Terraform is an Infrastructure as Code tool developed by HashiCorp. It allows us to provision and manage infrastructure using declarative HCL configuration files.

### Q2. What is IaC?

Infrastructure as Code is the practice of managing infrastructure through machine-readable configuration files rather than manual configuration.

### Q3. What is Terraform architecture?

Terraform uses Terraform Core to read configuration, build dependency graphs, compare state and generate execution plans. Providers communicate with external platforms through APIs.

### Q4. What is a Terraform provider?

A provider is a plugin that allows Terraform to communicate with an external service such as AWS, Azure, Kubernetes or GitHub.

### Q5. Why do we need the AWS provider?

The AWS provider allows Terraform to communicate with AWS APIs and manage resources such as EC2, S3, VPC, EBS and RDS.

### Q6. What is the purpose of terraform init?

It initializes the Terraform working directory and downloads the required providers and modules.

### Q7. What is the difference between terraform plan and terraform apply?

- `plan` previews the changes Terraform intends to make.
- `apply` executes those changes.

### Q8. What is terraform fmt?

It automatically formats Terraform configuration files into a consistent style.

### Q9. What is terraform validate?

It checks Terraform configuration syntax and internal consistency.

### Q10. What is Terraform state?

State is Terraform's record of the resources it manages and their known attributes. Terraform uses it to determine infrastructure changes.

### Q11. Does Terraform directly create AWS resources?

No. Terraform uses the AWS provider, which communicates with AWS APIs to provision and manage resources.

### Q12. Can multiple `.tf` files work together?

Yes. Terraform automatically loads all `.tf` files in the same root module directory as one configuration.

### Q13. What happens if we run terraform destroy?

Terraform proposes to destroy the resources managed by the current configuration and state. After confirmation, it executes the destruction.

---

## 12. Session 1 Practical Checklist

- [ ] Understand Infrastructure as Code.
- [ ] Understand what Terraform is.
- [ ] Install Terraform on Windows.
- [ ] Configure Terraform in PATH.
- [ ] Verify Terraform version.
- [ ] Install and configure AWS CLI.
- [ ] Configure AWS credentials.
- [ ] Verify AWS identity using STS.
- [ ] Understand Terraform architecture.
- [ ] Understand Terraform Core.
- [ ] Understand Terraform providers.
- [ ] Understand Terraform state.
- [ ] Configure AWS provider.
- [ ] Understand HCL resource syntax.
- [ ] Practice Terraform lifecycle commands.
- [ ] Understand multiple `.tf` files in one directory.
- [ ] Configure `.gitignore` for Terraform.

---

## 13. Key Takeaways

1. Terraform is an Infrastructure as Code tool.
2. Terraform uses HCL configuration files.
3. Terraform Core processes configuration and plans infrastructure changes.
4. Providers connect Terraform to external platforms.
5. AWS provider communicates with AWS APIs.
6. State tracks resources managed by Terraform.
7. `terraform init` initializes the working directory.
8. `terraform fmt` formats code.
9. `terraform validate` checks configuration.
10. `terraform plan` previews infrastructure changes.
11. `terraform apply` provisions infrastructure.
12. `terraform destroy` destroys managed infrastructure.

**Session 1 objective:** Understand Terraform fundamentals, configure Terraform and AWS, learn the architecture, and become comfortable with the Terraform lifecycle commands.