# Terraform – Session 2: Variables, Precedence & AWS VPC

## 1. What are Terraform Variables?

Terraform variables allow us to pass dynamic values into Terraform configurations instead of hardcoding values inside resource blocks.

Variables make Terraform configurations:

- Reusable
- Flexible
- Easy to maintain
- Environment-independent
- Easier to manage across Dev, QA and Production

### Without variables

```hcl
resource "aws_instance" "example" {
  ami           = "ami-123456"
  instance_type = "t3.micro"
}
```

If we want to change the instance type, we need to modify the resource configuration.

### With variables

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = var.instance_type
}
```

Now we can change the values without modifying the resource block.

---

## 2. Four Commonly Used Terraform Variable Categories

In Terraform, people commonly discuss four categories of values:

1. Input variables
2. Local values
3. Output values
4. Environment variables

**Important:** These are not four official types of Terraform input variables. Input, local and output values are Terraform language constructs; environment variables are supplied through the execution environment.

### 2.1 Input Variables

Input variables allow users to pass values into a Terraform configuration.

They are declared using the `variable` block.

Example – `variables.tf`:

```hcl
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "EC2 AMI ID"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
```

Using variables inside resources:

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Environment = var.environment
  }
}
```

Here, `var.instance_type` accesses the input variable.

**Real-time use cases:**

- Passing different EC2 instance types.
- Passing VPC CIDR blocks.
- Passing subnet CIDR blocks.
- Passing AWS region.
- Passing environment names.
- Passing database configurations.

### 2.2 Local Values

Local values allow us to define reusable expressions or calculated values inside Terraform.

They are declared using the `locals` block.

Example:

```hcl
locals {
  project_name = "payment-app"

  common_tags = {
    Project     = local.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
```

Use local values in a resource:

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = local.common_tags
}
```

Access local values using:

```hcl
local.project_name
```

**Real-time use cases:**

- Common resource tags.
- Resource naming conventions.
- Calculating subnet CIDRs.
- Reusing configuration expressions.
- Standardizing naming across environments.

### 2.3 Output Values

Output values expose useful information from Terraform after resources are created.

They are declared using the `output` block.

Example – `outputs.tf`:

```hcl
output "instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.example.id
}

output "public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.example.public_ip
}
```

Run:

```bash
terraform output
```

Example output:

```text
instance_id = "i-0123456789abcdef0"
public_ip   = "54.x.x.x"
```

**Real-time use cases:**

- Displaying EC2 instance IDs.
- Displaying public IP addresses.
- Displaying VPC IDs.
- Sharing subnet IDs with another configuration.
- Exposing load balancer DNS names.

### 2.4 Environment Variables

Environment variables are values supplied through the operating system or shell.

Terraform recognizes environment variables prefixed with `TF_VAR_` as input variable values.

Example:

```bash
export TF_VAR_instance_type="t3.small"
```

For Windows PowerShell:

```powershell
$env:TF_VAR_instance_type = "t3.small"
```

If `instance_type` is declared in `variables.tf`, Terraform can automatically use this value.

Example:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

The environment variable overrides the default.

**Real-time use cases:**

- CI/CD pipelines.
- GitHub Actions.
- Jenkins pipelines.
- Supplying environment-specific configuration.
- Passing sensitive values without writing them directly into `.tf` files.

Note: Environment variables are not automatically secure. Protect CI/CD logs, runner environments and secret values.

---

## 3. Terraform Variable Types

Input variables also support different data types.

| Type | Description | Example |
|---|---|---|
| string | Text value | `"t3.micro"` |
| number | Numeric value | `10` |
| bool | True or false | `true` |
| list | Ordered collection | `["a", "b"]` |
| set | Unique collection | `toset(["a", "b"])` |
| map | Key-value collection | `{dev = "t3.micro"}` |
| object | Structured attributes | `{name = "app", size = 10}` |
| tuple | Ordered values with defined element types | `["app", 10]` |

Example:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "volume_size" {
  type    = number
  default = 10
}

variable "enable_monitoring" {
  type    = bool
  default = true
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-west-2a", "us-west-2b"]
}

variable "instance_tags" {
  type = map(string)

  default = {
    Environment = "dev"
    Project     = "demo"
  }
}
```

---

## 4. Terraform Variable Precedence

Terraform supports multiple ways of assigning input variable values.

When the same variable is assigned from multiple sources, Terraform follows a precedence order.

### Variable precedence – lowest to highest

| Priority | Source | Example |
|---|---|---|
| 1 | Variable default | `default = "t3.micro"` |
| 2 | `terraform.tfvars` | `instance_type = "t3.small"` |
| 3 | `*.auto.tfvars` files | `dev.auto.tfvars` |
| 4 | `-var` and `-var-file` CLI arguments | `-var="instance_type=t3.large"` |
| 5 | Environment variables | `TF_VAR_instance_type` |

**Important:** If multiple `-var` or `-var-file` arguments are supplied, later assignments take precedence over earlier assignments. Environment variables have lower precedence than variable definition files and CLI assignments.

### Example

`variables.tf`:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

`terraform.tfvars`:

```hcl
instance_type = "t3.small"
```

`dev.auto.tfvars`:

```hcl
instance_type = "t3.medium"
```

Environment variable:

```bash
export TF_VAR_instance_type="t3.large"
```

Run:

```bash
terraform plan
```

The value will be:

```text
t3.medium
```

Why?

Because auto-loaded variable files have higher precedence than the default and environment variable.

Now run:

```bash
terraform plan -var="instance_type=t3.xlarge"
```

The final value will be:

```text
t3.xlarge
```

Because the CLI `-var` argument has higher precedence.

### Important CLI example

```bash
terraform plan \
  -var-file="dev.tfvars" \
  -var="instance_type=t3.large"
```

The explicit `-var` value takes precedence over the value from `dev.tfvars`.

---

## 5. Real-Time DevOps Example – Dev, QA and Production

Suppose a company has three environments.

| Environment | EC2 Instance Type | Environment |
|---|---|---|
| Dev | t3.micro | dev |
| QA | t3.small | qa |
| Production | t3.medium | prod |

Instead of writing three separate EC2 configurations, we can reuse one Terraform configuration.

### Project structure

```text
terraform-environments/
│
├── provider.tf
├── variables.tf
├── main.tf
├── dev.tfvars
├── qa.tfvars
└── prod.tfvars
```

`variables.tf`:

```hcl
variable "instance_type" {
  type = string
}

variable "environment" {
  type = string
}
```

`main.tf`:

```hcl
resource "aws_instance" "app" {
  ami           = "ami-xxxxxxxx"
  instance_type = var.instance_type

  tags = {
    Name        = "application"
    Environment = var.environment
  }
}
```

`dev.tfvars`:

```hcl
instance_type = "t3.micro"
environment   = "dev"
```

`qa.tfvars`:

```hcl
instance_type = "t3.small"
environment   = "qa"
```

`prod.tfvars`:

```hcl
instance_type = "t3.medium"
environment   = "prod"
```

### Deploy Dev

```bash
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

### Deploy QA

```bash
terraform plan -var-file="qa.tfvars"
terraform apply -var-file="qa.tfvars"
```

### Deploy Production

```bash
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

**Production note:** These commands use the same Terraform state by default. For real separate environments, use separate state files or separate root directories with independent backends/workspaces as appropriate. Never accidentally apply a QA or production configuration to the wrong state.

---

# PART 2 – AWS VPC USING TERRAFORM

## 6. What is a VPC?

VPC stands for Virtual Private Cloud.

It is a logically isolated virtual network inside AWS where we can launch AWS resources such as:

- EC2 instances.
- RDS databases.
- Load balancers.
- EKS clusters.
- Other networking resources.

A VPC allows us to control:

- IP address ranges.
- Subnets.
- Route tables.
- Internet connectivity.
- Network access and security.

### Example VPC architecture

```text
                    AWS VPC
                  10.0.0.0/16
                        |
             -----------------------
             |                     |
        Public Subnet         Private Subnet
        10.0.1.0/24           10.0.2.0/24
             |                     |
           EC2-1                  EC2-2
             |                     |
        Public RT              Private RT
             |                     |
       Internet Gateway          Local
             |
          Internet
```

The private subnet does not have a direct Internet Gateway route.

---

## 7. Terraform VPC Practical

### Practical objective

Create:

1. VPC.
2. Public subnet.
3. Private subnet.
4. Internet Gateway.
5. Public route table.
6. Public route to Internet Gateway.
7. Public route table association.
8. Private route table.
9. Private route table association.

### Project structure

```text
terraform-vpc-practical/
│
├── provider.tf
├── variables.tf
├── terraform.tfvars
├── vpc.tf
├── subnet.tf
├── igw.tf
├── route-table.tf
└── outputs.tf
```

### 7.1 provider.tf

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
  region = var.aws_region
}
```

### 7.2 variables.tf

```hcl
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Private subnet CIDR"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "Availability Zone"
  type        = string
  default     = "us-west-2a"
}
```

### 7.3 terraform.tfvars

```hcl
aws_region          = "us-west-2"
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"
availability_zone   = "us-west-2a"
```

### 7.4 Create VPC – vpc.tf

```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "terraform-vpc"
  }
}
```

Explanation:

- `cidr_block`: Defines the VPC IPv4 range.
- `enable_dns_support`: Enables DNS resolution.
- `enable_dns_hostnames`: Enables DNS hostnames for supported instances.

### 7.5 Create Subnets – subnet.tf

Public subnet:

```hcl
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}
```

Private subnet:

```hcl
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name = "private-subnet"
  }
}
```

Explanation:

- Public subnet: Instances can receive public IPv4 addresses automatically when launched, if applicable.
- Private subnet: Does not automatically assign public IPv4 addresses.

**Important:** A subnet is not made public merely by enabling public IP assignment. Its route table must also have a route to an Internet Gateway.

### 7.6 Create Internet Gateway – igw.tf

```hcl
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "terraform-igw"
  }
}
```

Purpose:

An Internet Gateway provides a path for internet communication for eligible resources in a VPC.

It must be attached to the VPC.

### 7.7 Create Route Tables – route-table.tf

Public route table:

```hcl
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}
```

Associate public subnet:

```hcl
resource "aws_route_table_association" "public_association" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}
```

Private route table:

```hcl
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "private-route-table"
  }
}
```

Associate private subnet:

```hcl
resource "aws_route_table_association" "private_association" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private_rt.id
}
```

The private route table has the automatically available local VPC route. It does not have a default route to the Internet Gateway.

### 7.8 outputs.tf

```hcl
output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.igw.id
}

output "public_route_table_id" {
  value = aws_route_table.public_rt.id
}

output "private_route_table_id" {
  value = aws_route_table.private_rt.id
}
```

---

## 8. VPC Practical – Terraform Lifecycle

Run these commands from the VPC project directory.

Initialize:

```bash
terraform init
```

Format:

```bash
terraform fmt
```

Validate:

```bash
terraform validate
```

Preview:

```bash
terraform plan
```

Create infrastructure:

```bash
terraform apply
```

View outputs:

```bash
terraform output
```

List resources:

```bash
terraform state list
```

Destroy infrastructure:

```bash
terraform destroy
```

---

## 9. VPC Networking – Important Concepts

### Public subnet

A subnet with a route to an Internet Gateway can be public.

For an EC2 instance to communicate directly with the internet over IPv4, it generally needs:

- A public IPv4 address or Elastic IP.
- A route to the Internet Gateway.
- Suitable security group rules.
- Suitable network ACL rules.

### Private subnet

A subnet without a direct route to an Internet Gateway is private.

It can communicate within the VPC using the local route.

If private instances need outbound internet connectivity, a NAT Gateway can be configured in a public subnet, with a default route in the private route table pointing to the NAT Gateway.

### Route table comparison

| Feature | Public RT | Private RT |
|---|---|---|
| Local route | Yes | Yes |
| `0.0.0.0/0` to IGW | Yes | No |
| Direct internet route | Yes | No |
| NAT route | Optional | Optional |
| Associated subnet | Public | Private |

---

## 10. Interview Questions

### Q1. What is the difference between input variables and local values?

Input variables receive values from outside the configuration. Local values define reusable expressions inside the configuration.

### Q2. What is the purpose of output values?

Outputs expose useful information from Terraform-managed resources.

### Q3. What is TF_VAR?

It is an environment variable prefix used to provide values for Terraform input variables.

Example:

```bash
export TF_VAR_instance_type="t3.micro"
```

### Q4. What is Terraform variable precedence?

It defines which assigned value Terraform uses when the same input variable is supplied through multiple sources.

### Q5. What is a VPC?

A VPC is a logically isolated virtual network in AWS.

### Q6. What is a subnet?

A subnet is a smaller IP address range inside a VPC.

### Q7. What is an Internet Gateway?

An Internet Gateway allows eligible VPC resources to communicate with the internet when routing and addressing are correctly configured.

### Q8. What is a route table?

A route table contains rules that determine where network traffic from a subnet is directed.

### Q9. What is a route table association?

It associates a subnet with a route table.

### Q10. What makes a subnet public?

A route to an Internet Gateway in its associated route table, together with the required addressing and security configuration, makes internet connectivity possible.

### Q11. Can a private subnet access the internet?

Not directly through an Internet Gateway. It can have outbound internet access through a NAT Gateway or another suitable network path.

---

## 11. Session 2 Practical Checklist

### Terraform variables

- [ ] Understand input variables.
- [ ] Understand local values.
- [ ] Understand output values.
- [ ] Understand environment variables.
- [ ] Understand Terraform data types.
- [ ] Practice variable precedence.
- [ ] Create Dev, QA and Production `.tfvars` files.
- [ ] Deploy the same configuration with different variable files.

### AWS VPC

- [ ] Create VPC.
- [ ] Create public subnet.
- [ ] Create private subnet.
- [ ] Create Internet Gateway.
- [ ] Attach Internet Gateway to VPC.
- [ ] Create public route table.
- [ ] Add default route to Internet Gateway.
- [ ] Associate public subnet.
- [ ] Create private route table.
- [ ] Associate private subnet.
- [ ] Verify routing in AWS Console.
- [ ] Run Terraform destroy.

---

## 12. Key Takeaways

1. Input variables make Terraform configurations reusable.
2. Local values help reuse calculated or common values.
3. Outputs expose resource information.
4. Environment variables can supply Terraform input variable values.
5. Variable precedence determines which value Terraform uses.
6. `.tfvars` files help manage Dev, QA and Production configuration.
7. VPC creates an isolated AWS network.
8. Subnets divide the VPC address range.
9. Internet Gateway provides an internet path.
10. Route tables control traffic direction.
11. Public and private subnets use different routing configurations.

**Session 2 objective:** Understand Terraform variables, their precedence and real-time usage, then provision an AWS VPC with public and private subnets using Terraform.