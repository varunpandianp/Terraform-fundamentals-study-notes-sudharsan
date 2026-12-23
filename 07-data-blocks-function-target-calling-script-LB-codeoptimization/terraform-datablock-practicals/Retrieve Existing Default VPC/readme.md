# Terraform – Create Subnet, Security Group and EC2 Using Existing VPC

## Overview

This practical demonstrates how to use Terraform Data Sources and Resources together to provision AWS infrastructure.

Instead of creating a new VPC, Terraform retrieves an existing VPC and creates a new subnet, Security Group and EC2 instance inside it.

## Architecture

```text
                  Existing AWS VPC
                         |
                    Data Source
                         |
             data.aws_vpc.existing_vpc
                         |
              +----------+----------+
              |                     |
              v                     v
         New Subnet            New Security Group
              |                     |
              +----------+----------+
                         |
                         v
                    EC2 Instance
                         |
                 Attached Security Group
```

## What This Practical Covers

- Retrieving an existing VPC using Terraform Data Source.
- Creating a subnet inside an existing VPC.
- Creating a Security Group inside an existing VPC.
- Configuring SSH and HTTP ingress rules.
- Configuring outbound traffic using the egress rule.
- Creating an EC2 instance using Terraform variables.
- Attaching a Security Group to an EC2 instance.
- Using Terraform outputs to display infrastructure information.
- Understanding resource dependencies.

## Terraform Concepts

| Concept | Implementation |
|---|---|
| Provider | AWS provider configuration |
| Data Source | Retrieve existing VPC |
| Variables | AMI ID, instance type, subnet CIDR and names |
| Resources | Subnet, Security Group and EC2 |
| Outputs | VPC, subnet, SG and EC2 details |

## Project Structure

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

## Infrastructure Details

### Existing Infrastructure

- Existing AWS VPC.
- AWS region: `us-west-2`.

### New Infrastructure

- One subnet.
- One Security Group.
- One EC2 instance.

### Security Group Rules

| Direction | Protocol | Port | Source / Destination |
|---|---|---|---|
| Inbound | TCP | 22 | Your public IP `/32` |
| Inbound | TCP | 80 | `0.0.0.0/0` |
| Outbound | All | All | `0.0.0.0/0` |

## Terraform Commands

```bash
# Initialize provider
terraform init

# Format files
terraform fmt -recursive

# Validate configuration
terraform validate

# Review infrastructure changes
terraform plan

# Create infrastructure
terraform apply

# Display outputs
terraform output

# Destroy created resources
terraform destroy
```

## Expected Outputs

After successful execution, Terraform displays:

- Existing VPC ID.
- Existing VPC CIDR.
- Newly created subnet ID.
- Newly created Security Group ID.
- EC2 instance ID.
- EC2 public IP.
- EC2 private IP.

## Important Learning Points

1. A Terraform data block retrieves existing infrastructure.
2. A Terraform resource block creates new infrastructure.
3. An existing VPC can be reused without recreating it.
4. A new subnet must use a valid CIDR range inside the VPC CIDR.
5. A Security Group belongs to a VPC.
6. An EC2 instance is launched inside a subnet.
7. `vpc_security_group_ids` attaches Security Groups to EC2.
8. A public subnet requires a route to an Internet Gateway.
9. Terraform automatically determines dependencies from resource references.
10. A data source does not cause Terraform to destroy the existing VPC.

## Important Notes

- Replace placeholder VPC IDs with your actual existing VPC ID.
- Use a valid AMI ID from the configured AWS region.
- Update the SSH CIDR with your own public IP address.
- Verify that the subnet CIDR does not overlap with existing subnets.
- Confirm the Internet Gateway and route table configuration if public internet access is required.
- Do not commit AWS access keys, secret keys, private keys or sensitive `terraform.tfvars` values to GitHub.

## Cleanup

```bash
terraform destroy
```

Only the resources managed by this practical are destroyed. The existing VPC is not destroyed because it is referenced through a data source.

## Learning Outcome

Successfully practised combining Terraform Data Sources and Resources to retrieve existing AWS infrastructure and provision additional infrastructure inside an existing VPC.

**Technologies:** AWS VPC, AWS Subnet, AWS Security Group, Amazon EC2, Terraform, HCL, AWS Provider.