# Terraform Practical: Create Subnet, Security Group and EC2 Using an Existing VPC

## 1. Practical Objective

In this practical, we will use Terraform to retrieve an existing AWS VPC and create new infrastructure inside it.

We will use Terraform Data Sources to retrieve existing infrastructure and Terraform Resources to create new infrastructure.

### Infrastructure to create

1. Retrieve an existing VPC.
2. Create a new subnet inside the existing VPC.
3. Create a new Security Group inside the existing VPC.
4. Configure inbound and outbound Security Group rules.
5. Create an EC2 instance inside the newly created subnet.
6. Attach the Security Group to the EC2 instance.
7. Display the infrastructure details using Terraform outputs.

## 2. Terraform Concepts Used

| Terraform block | Purpose |
|---|---|
| `provider` | Configures AWS provider |
| `data` | Retrieves existing AWS infrastructure |
| `variable` | Declares input variables |
| `resource` | Creates new AWS infrastructure |
| `output` | Displays resource information |
| `terraform.tfvars` | Supplies variable values |

## 3. Architecture

Existing AWS VPC
- Retrieve existing VPC using `data.aws_vpc`.
- Create a new subnet inside the VPC.
- Create a new Security Group inside the VPC.
- Create EC2 inside the new subnet.
- Attach the Security Group to EC2.

The VPC already exists. Terraform will not recreate it.

## 4. Folder Structure

```text
terraform-existing-vpc-practical/
│
├── provider.tf
├── data.tf
├── variables.tf
├── terraform.tfvars
├── subnet.tf
├── security-group.tf
├── ec2.tf
├── outputs.tf
└── .gitignore
```

## 5. Configure AWS Provider

File: `provider.tf`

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

Explanation:

- `required_providers` specifies the AWS provider.
- `hashicorp/aws` is the official Terraform AWS provider.
- `region` specifies the AWS region where resources will be created.
- Terraform uses AWS credentials from the configured AWS credential sources.

## 6. Retrieve Existing VPC Using Data Block

File: `data.tf`

```hcl
data "aws_vpc" "existing_vpc" {
  id = "vpc-xxxxxxxxxxxxxxxxx"
}
```

Replace the placeholder with your existing VPC ID.

Explanation:

- `data` retrieves existing AWS infrastructure.
- `aws_vpc` is the AWS VPC data source.
- `existing_vpc` is the local Terraform reference name.
- `id` identifies the existing VPC.

Important:

We are not creating a new VPC here. We are retrieving an existing VPC.

To reference its ID:

```hcl
data.aws_vpc.existing_vpc.id
```

To reference its CIDR:

```hcl
data.aws_vpc.existing_vpc.cidr_block
```

## 7. Declare Input Variables

File: `variables.tf`

```hcl
variable "ami_id" {
  description = "AMI ID for EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "instance_name" {
  description = "Name of EC2 instance"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for new subnet"
  type        = string
}

variable "subnet_name" {
  description = "Name of new subnet"
  type        = string
}

variable "my_public_ip" {
  description = "Public IPv4 address allowed to access SSH"
  type        = string
}
```

## 8. Assign Variable Values

File: `terraform.tfvars`

```hcl
ami_id        = "ami-xxxxxxxxxxxxxxxxx"
instance_type = "t2.micro"
instance_name = "terraform-data-block-ec2"

subnet_cidr = "10.0.10.0/24"
subnet_name = "terraform-public-subnet"

my_public_ip = "YOUR_PUBLIC_IP"
```

Important:

- The AMI must exist in the configured AWS region.
- The AMI architecture must be compatible with the instance type.
- The subnet CIDR must be within the existing VPC CIDR and must not overlap with existing subnet ranges.
- Replace `YOUR_PUBLIC_IP` with your public IPv4 address, without `/32`. We will add `/32` in the Security Group rule.

## 9. Create a New Subnet Inside Existing VPC

File: `subnet.tf`

```hcl
resource "aws_subnet" "public_subnet" {
  vpc_id            = data.aws_vpc.existing_vpc.id
  cidr_block        = var.subnet_cidr
  availability_zone = "us-west-2a"

  map_public_ip_on_launch = true

  tags = {
    Name = var.subnet_name
  }
}
```

Explanation:

- `aws_subnet` creates a new subnet.
- `vpc_id` references the existing VPC retrieved through the data block.
- `cidr_block` defines the subnet IP range.
- `availability_zone` specifies the AWS Availability Zone.
- `map_public_ip_on_launch = true` requests automatic public IPv4 assignment for newly launched instances in this subnet.

Important:

`map_public_ip_on_launch = true` does not itself make a subnet public.

For actual internet connectivity, the subnet also needs an associated route table with a default route to an Internet Gateway. The VPC must have an attached Internet Gateway.

## 10. Create Security Group Inside Existing VPC

File: `security-group.tf`

```hcl
resource "aws_security_group" "ec2_sg" {
  name        = "terraform-ec2-sg"
  description = "Security group for Terraform EC2 instance"

  vpc_id = data.aws_vpc.existing_vpc.id

  # Inbound SSH access
  ingress {
    description = "SSH access from my public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    cidr_blocks = ["${var.my_public_ip}/32"]
  }

  # Inbound HTTP access
  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound access
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-ec2-sg"
  }
}
```

### Security Group explanation

**VPC ID**

```hcl
vpc_id = data.aws_vpc.existing_vpc.id
```

Creates the Security Group within the existing VPC.

**SSH ingress**

```hcl
from_port   = 22
to_port     = 22
protocol    = "tcp"
cidr_blocks = ["${var.my_public_ip}/32"]
```

Allows SSH access from one specified public IPv4 address.

**HTTP ingress**

```hcl
from_port   = 80
to_port     = 80
protocol    = "tcp"
cidr_blocks = ["0.0.0.0/0"]
```

Allows HTTP traffic from any IPv4 address.

**Egress**

```hcl
from_port   = 0
to_port     = 0
protocol    = "-1"
cidr_blocks = ["0.0.0.0/0"]
```

Allows all outbound IP protocols to all IPv4 destinations.

`protocol = "-1"` means all protocols.

## 11. Create EC2 Instance

File: `ec2.tf`

```hcl
resource "aws_instance" "my_server" {

  ami           = var.ami_id
  instance_type = var.instance_type

  # Place EC2 in the newly created subnet
  subnet_id = aws_subnet.public_subnet.id

  # Attach newly created Security Group
  vpc_security_group_ids = [
    aws_security_group.ec2_sg.id
  ]

  # Request a public IP address
  associate_public_ip_address = true

  tags = {
    Name = var.instance_name
  }
}
```

### Explanation

**AMI**

```hcl
ami = var.ami_id
```

Uses the AMI ID supplied through `terraform.tfvars`.

**Instance type**

```hcl
instance_type = var.instance_type
```

Uses the instance type supplied through the variable.

**Subnet**

```hcl
subnet_id = aws_subnet.public_subnet.id
```

Places the EC2 instance inside the subnet created by Terraform.

**Security Group**

```hcl
vpc_security_group_ids = [
  aws_security_group.ec2_sg.id
]
```

Attaches the newly created Security Group to EC2.

Important difference:

- `vpc_id` in Security Group configuration determines which VPC owns the Security Group.
- `vpc_security_group_ids` in EC2 configuration attaches the Security Group to the EC2 instance.

## 12. Terraform Outputs

File: `outputs.tf`

```hcl
output "vpc_id" {
  description = "Existing VPC ID"
  value       = data.aws_vpc.existing_vpc.id
}

output "vpc_cidr" {
  description = "Existing VPC CIDR"
  value       = data.aws_vpc.existing_vpc.cidr_block
}

output "subnet_id" {
  description = "Newly created subnet ID"
  value       = aws_subnet.public_subnet.id
}

output "security_group_id" {
  description = "Newly created Security Group ID"
  value       = aws_security_group.ec2_sg.id
}

output "ec2_instance_id" {
  description = "New EC2 instance ID"
  value       = aws_instance.my_server.id
}

output "ec2_public_ip" {
  description = "EC2 public IP address"
  value       = aws_instance.my_server.public_ip
}

output "ec2_private_ip" {
  description = "EC2 private IP address"
  value       = aws_instance.my_server.private_ip
}
```

## 13. Execute Terraform Commands

Run the following commands from the root practical directory.

### Step 1: Initialize Terraform

```bash
terraform init
```

Downloads and initializes the AWS provider.

### Step 2: Format Terraform files

```bash
terraform fmt -recursive
```

Formats the Terraform configuration.

### Step 3: Validate Terraform configuration

```bash
terraform validate
```

Checks Terraform configuration syntax and consistency.

### Step 4: Generate execution plan

```bash
terraform plan
```

Checks what Terraform intends to create.

Expected resources:

- One subnet
- One Security Group
- One EC2 instance

The existing VPC is only read through a data source.

### Step 5: Apply configuration

```bash
terraform apply
```

Creates the resources after approval.

### Step 6: View outputs

```bash
terraform output
```

Displays VPC ID, subnet ID, Security Group ID and EC2 details.

## 14. Understand the Resource Dependency

Terraform automatically identifies dependencies through resource references.

```text
Existing VPC
    |
    | Data Source
    v
data.aws_vpc.existing_vpc
    |
    +---------------------------+
    |                           |
    v                           v
New Subnet                 New Security Group
    |                           |
    +-------------+-------------+
                  |
                  v
             New EC2 Instance
```

The subnet and Security Group both depend on the existing VPC.

The EC2 instance depends on the newly created subnet and Security Group.

Terraform automatically determines the creation order. You do not need `depends_on` for these explicit references.

## 15. Important Difference: Data vs Resource

| Infrastructure | Terraform block | Action |
|---|---|---|
| Existing VPC | Data | Retrieve |
| New subnet | Resource | Create |
| New Security Group | Resource | Create |
| EC2 instance | Resource | Create |
| EC2 outputs | Output | Display information |

## 16. AWS Network Requirements

For successful SSH access to your EC2 instance, verify all of the following:

1. The subnet CIDR is valid and belongs to the existing VPC.
2. The subnet has an explicit route table association or uses the main route table.
3. The route table has `0.0.0.0/0` pointing to an attached Internet Gateway.
4. The EC2 instance receives a public IPv4 address.
5. The Security Group allows TCP port 22 from your public IP.
6. Network ACL rules permit the required traffic.
7. The EC2 operating system and SSH service are running.
8. You have the correct private key for the EC2 key pair.

A public IP and Security Group rule alone do not guarantee internet connectivity.

## 17. Cleanup

After completing the practical, remove the resources created by Terraform:

```bash
terraform destroy
```

Terraform will destroy the EC2 instance, Security Group and subnet created by this configuration.

The existing VPC is not destroyed because it is managed through a data source, not a Terraform resource.

Always review the destroy plan before confirming.

## 18. Interview Questions

**Q1. What is a Terraform data block?**

A data block retrieves information about existing infrastructure without creating or managing that infrastructure.

**Q2. Can we create a subnet inside an existing VPC using Terraform?**

Yes. Retrieve the VPC using `data "aws_vpc"` and use its ID in the subnet resource's `vpc_id` argument.

**Q3. Why do we use `data.aws_vpc.existing_vpc.id`?**

To reference the ID of the existing VPC retrieved by the data source.

**Q4. Why do we use `vpc_security_group_ids` in EC2?**

To attach one or more Security Groups to an EC2 instance in a VPC using their IDs.

**Q5. What is the difference between `vpc_id` and `subnet_id`?**

`vpc_id` identifies the VPC that owns the subnet or Security Group. `subnet_id` specifies where the EC2 instance is launched.

**Q6. Does Terraform create the VPC in this practical?**

No. Terraform retrieves the existing VPC using a data source.

**Q7. Does `map_public_ip_on_launch = true` make a subnet public?**

No. A public subnet also requires an Internet Gateway route in its associated route table.

**Q8. What does protocol `-1` mean?**

It represents all IP protocols.

## 19. Learning Takeaway

In this practical, we learned how to combine Terraform Data Sources and Resources.

We retrieved an existing VPC and reused its ID to create a new subnet and Security Group. Then we launched a new EC2 instance inside that subnet and attached the Security Group.

This demonstrates how Terraform can reuse existing AWS infrastructure while provisioning additional infrastructure without recreating the entire network.