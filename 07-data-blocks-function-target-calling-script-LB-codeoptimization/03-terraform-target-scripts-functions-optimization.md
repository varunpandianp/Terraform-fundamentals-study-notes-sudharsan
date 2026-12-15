# Terraform Target Apply, Target Destroy, Script Execution and Code Optimization

# 1. Terraform Target Apply

## 1.1 What is Target Apply?

Terraform target apply allows us to apply changes to a specific resource or module instead of applying changes to the entire infrastructure configuration.

Normally, when we execute:

```bash
terraform apply
```

Terraform checks the entire configuration and plans the required infrastructure changes.

But sometimes we need to apply changes to only one particular resource.

For that purpose, we use the `-target` option.

### Syntax

```bash
terraform apply -target=RESOURCE_ADDRESS
```

### Example

Suppose our Terraform configuration contains:

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = "t3.micro"
}
```

To apply only the VPC:

```bash
terraform apply -target=aws_vpc.main
```

To apply only the EC2 instance:

```bash
terraform apply -target=aws_instance.web
```

To target multiple resources:

```bash
terraform apply \
  -target=aws_vpc.main \
  -target=aws_instance.web
```

## 1.2 Target Apply with Terraform Modules

Suppose you have:

```hcl
module "my_ec2" {
  source = "./modules/ec2"
}
```

Inside the module:

```hcl
resource "aws_instance" "server" {
  ami           = var.ami_id
  instance_type = var.instance_type
}
```

To target the EC2 instance inside the module:

```bash
terraform apply -target=module.my_ec2.aws_instance.server
```

To target the entire module:

```bash
terraform apply -target=module.my_ec2
```

## 1.3 Target Apply with Count

Suppose:

```hcl
resource "aws_instance" "web" {
  count         = 3
  ami           = var.ami_id
  instance_type = "t3.micro"
}
```

Terraform creates:

```text
aws_instance.web[0]
aws_instance.web[1]
aws_instance.web[2]
```

To target only the second instance:

```bash
terraform apply -target='aws_instance.web[1]'
```

Remember: Resource indexes start from zero.

## 1.4 Target Apply with For_Each

Example:

```hcl
resource "aws_instance" "web" {
  for_each = toset(["dev", "qa", "prod"])

  ami           = var.ami_id
  instance_type = "t3.micro"

  tags = {
    Name = each.key
  }
}
```

To target only the production instance:

```bash
terraform apply -target='aws_instance.web["prod"]'
```

## 1.5 When Do We Use Target Apply?

- Debugging a specific resource.
- Recovering a particular resource after an error.
- Performing a limited operation during infrastructure troubleshooting.
- Applying a specific module while investigating a larger configuration.

**Important:** Targeting is an exceptional troubleshooting tool, not a normal deployment strategy. Terraform may also include dependencies required by the targeted resource. Always review the generated plan.

---

# 2. Terraform Target Destroy

## 2.1 What is Target Destroy?

Target destroy allows us to destroy a specific Terraform-managed resource or module instead of destroying the entire infrastructure.

### Syntax

```bash
terraform destroy -target=RESOURCE_ADDRESS
```

## 2.2 Example: Destroy Specific EC2

Configuration:

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = "t3.micro"
}

resource "aws_s3_bucket" "storage" {
  bucket = "my-unique-terraform-bucket-example"
}
```

Destroy only the EC2 instance:

```bash
terraform destroy -target=aws_instance.web
```

The S3 bucket is not targeted and normally remains managed by Terraform.

## 2.3 Destroy a Specific Module

```bash
terraform destroy -target=module.my_ec2
```

This targets the resources belonging to the selected module.

## 2.4 Destroy One Resource Created Using Count

```hcl
resource "aws_instance" "web" {
  count         = 3
  ami           = var.ami_id
  instance_type = "t3.micro"
}
```

Destroy only the first instance:

```bash
terraform destroy -target='aws_instance.web[0]'
```

## 2.5 Destroy One Resource Created Using For_Each

```bash
terraform destroy -target='aws_instance.web["prod"]'
```

## 2.6 Difference Between Apply and Destroy

| Command | Purpose |
|---|---|
| `terraform apply` | Applies all planned changes |
| `terraform apply -target=...` | Targets a particular resource or module |
| `terraform destroy` | Destroys all managed resources in the current configuration/state |
| `terraform destroy -target=...` | Targets a particular resource or module for destruction |

## 2.7 Important Targeting Precautions

1. Targeted operations can leave the state temporarily inconsistent with the full configuration.
2. Terraform may include dependencies of the targeted resource.
3. Targeting does not guarantee that only one physical resource will change.
4. Do not use targeted apply for every normal deployment.
5. Review the plan before approving any targeted operation.
6. After a targeted operation, run a normal `terraform plan` to identify remaining changes.

Recommended workflow:

```bash
terraform plan -target=aws_instance.web

terraform apply -target=aws_instance.web

terraform plan
```

The final normal plan helps you check whether the entire configuration is converged.

---

# 3. Calling Scripts in Terraform

## 3.1 Why do we need scripts in Terraform?

Terraform is primarily an Infrastructure as Code tool.

It provisions infrastructure such as:

- EC2
- VPC
- Subnets
- Security groups
- S3
- RDS
- Load balancers

But sometimes, after creating infrastructure, we need to execute operating system commands or scripts.

Examples:

- Install Nginx.
- Install Apache HTTP Server.
- Install Docker.
- Configure Linux packages.
- Create directories.
- Configure application services.
- Start an application.

Terraform provides several mechanisms to work with scripts.

## 3.2 Methods of executing scripts

| Method | Purpose |
|---|---|
| `user_data` | Run initialization scripts when an EC2 instance launches |
| `local-exec` | Execute commands on the machine running Terraform |
| `remote-exec` | Execute commands on a remote machine |
| `file` provisioner | Copy files to a remote machine |
| `templatefile()` | Generate a file from a Terraform template |

For most EC2 bootstrapping tasks, prefer EC2 user data or a dedicated configuration management tool such as Ansible.

---

# 4. Method 1 – Calling Scripts Using EC2 User Data

## What is User Data?

EC2 user data allows us to pass a script or configuration to an EC2 instance during its initialization.

Example use cases:

- Install Nginx.
- Install Docker.
- Update Linux packages.
- Configure a web server.
- Start an application.

### Step 1: Create a shell script

File: `scripts/install-nginx.sh`

```bash
#!/bin/bash

dnf update -y

dnf install nginx -y

systemctl enable nginx

systemctl start nginx

echo "Welcome to Terraform EC2" > /usr/share/nginx/html/index.html
```

This example assumes an Amazon Linux 2023 instance.

### Step 2: Call the script from Terraform

File: `main.tf`

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  user_data = file("${path.module}/scripts/install-nginx.sh")

  tags = {
    Name = "nginx-server"
  }
}
```

### Explanation

`file()` reads the contents of the local script.

`path.module` identifies the directory containing the current Terraform module.

The script content is passed to EC2 as user data.

### Step 3: Deploy

```bash
terraform init

terraform plan

terraform apply
```

After launching the instance, verify the web server using the instance's public IP, provided networking and security group rules permit HTTP traffic.

**Important:** User data generally runs during the initial boot of an instance. Changing user data does not automatically mean the script will run again on an already running instance. Behaviour depends on the EC2 launch and user-data configuration.

---

# 5. Method 2 – Using Local-Exec Provisioner

## What is local-exec?

The `local-exec` provisioner executes a command on the machine where Terraform is running.

For example, if Terraform runs on your Windows machine, the command runs locally on that machine.

### Example

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "local-exec-server"
  }

  provisioner "local-exec" {
    command = "echo EC2 instance created successfully"
  }
}
```

After the EC2 resource is created, Terraform executes the local command.

### Real-world examples

- Execute a local notification script.
- Generate a local configuration file.
- Call a deployment command.
- Trigger an external process.

### Calling a shell script

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  provisioner "local-exec" {
    command = "bash ${path.module}/scripts/notify.sh"
  }
}
```

Example script:

File: `scripts/notify.sh`

```bash
#!/bin/bash

echo "EC2 provisioning completed"
```

**Windows note:** The command above assumes Bash is available in PATH. Git Bash or another compatible shell may be needed.

---

# 6. Method 3 – Using Remote-Exec Provisioner

## What is remote-exec?

The `remote-exec` provisioner executes commands on a remote machine after Terraform connects to it.

For example:

Terraform runs on your laptop, but the commands execute on your AWS EC2 instance through SSH.

### Example

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  provisioner "remote-exec" {

    inline = [
      "sudo dnf update -y",
      "sudo dnf install nginx -y",
      "sudo systemctl enable nginx",
      "sudo systemctl start nginx"
    ]

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file(var.private_key_path)
      host        = self.public_ip
    }
  }
}
```

### Explanation

- `remote-exec` runs commands on the remote EC2 instance.
- `inline` contains commands to execute.
- `connection` configures SSH connectivity.
- `private_key` provides the SSH private key.
- `host` specifies the EC2 public IP.
- `self.public_ip` references the public IP of the current resource.

### Requirements

1. EC2 must be reachable over SSH.
2. Security group must allow SSH from the Terraform runner's IP.
3. The correct private key must be available.
4. The AMI must have a compatible SSH user.
5. Network connectivity must work.

**Production warning:** Provisioners are a last resort because Terraform cannot reliably model the effects of arbitrary commands. Prefer user data, Ansible, cloud-init or dedicated deployment systems where possible.

---

# 7. Method 4 – File Provisioner

The file provisioner copies a local file to a remote machine.

Example:

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  provisioner "file" {

    source      = "${path.module}/scripts/app.sh"
    destination = "/tmp/app.sh"

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file(var.private_key_path)
      host        = self.public_ip
    }
  }
}
```

The script is copied to:

```text
/tmp/app.sh
```

You can combine a file provisioner with a remote-exec provisioner to execute the copied script, but prefer cloud-init or configuration management for repeatable server setup.

---

# 8. Difference Between User Data, Local-Exec and Remote-Exec

| Feature | User Data | Local-Exec | Remote-Exec |
|---|---|---|---|
| Executes where? | EC2 instance | Terraform runner | Remote EC2 |
| Requires SSH? | No | No | Yes, in this example |
| Main use | Instance initialization | Local commands | Remote commands |
| Typical use | Install packages | Run local scripts | Configure remote server |
| Preferred for EC2 bootstrapping? | Yes | No | Usually avoid if alternatives exist |

---

# 9. Terraform Functions for Code Optimization

## 9.1 What are Terraform functions?

Terraform functions are built-in operations used to manipulate strings, numbers, lists, maps and other values.

They help us reduce repetitive code and dynamically create infrastructure.

### Important functions

| Function | Usage |
|---|---|
| `length()` | Count the number of elements |
| `element()` | Retrieve an element from a list |
| `lookup()` | Retrieve a value from a map |
| `join()` | Combine list elements into a string |
| `split()` | Split a string into a list |
| `upper()` | Convert text to uppercase |
| `lower()` | Convert text to lowercase |
| `toset()` | Convert a collection to a set |
| `tolist()` | Convert a collection to a list |
| `cidrsubnet()` | Calculate subnet CIDR |
| `format()` | Format a string |
| `merge()` | Combine maps |
| `concat()` | Combine lists |
| `distinct()` | Remove duplicate list values |
| `coalesce()` | Return the first non-null/non-empty string |
| `file()` | Read a file |
| `templatefile()` | Render a template file using variables |
| `lookup()` | Find a map value with an optional default |
| `try()` | Return the first expression that does not produce an error |

---

# 10. Optimizing Terraform Code Using Functions

## Example 1: Creating multiple subnets using count and length()

Without optimization:

```hcl
resource "aws_subnet" "public1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
}

resource "aws_subnet" "public2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
}

resource "aws_subnet" "public3" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.3.0/24"
}
```

Problem:

- Repeated resource blocks.
- Difficult to maintain.
- Adding another subnet requires more code.

Optimized approach:

```hcl
variable "subnets_cidr" {
  type = list(string)

  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]
}

resource "aws_subnet" "public" {

  count = length(var.subnets_cidr)

  vpc_id = aws_vpc.main.id

  cidr_block = var.subnets_cidr[count.index]

  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}
```

Now adding a subnet only requires adding another CIDR value.

## Example 2: Creating multiple subnets using for_each

```hcl
variable "subnets" {
  type = map(string)

  default = {
    public1 = "10.0.1.0/24"
    public2 = "10.0.2.0/24"
    public3 = "10.0.3.0/24"
  }
}

resource "aws_subnet" "public" {

  for_each = var.subnets

  vpc_id     = aws_vpc.main.id
  cidr_block = each.value

  tags = {
    Name = each.key
  }
}
```

Terraform creates:

```text
aws_subnet.public["public1"]
aws_subnet.public["public2"]
aws_subnet.public["public3"]
```

Difference:

- `count` uses numeric indexes.
- `for_each` uses keys from a map or members of a set.

For resources with stable names such as public and private subnets, `for_each` is often easier to maintain.

## Example 3: Using cidrsubnet()

Instead of manually calculating subnet CIDRs:

```hcl
resource "aws_subnet" "public" {
  count = 3

  vpc_id = aws_vpc.main.id

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    count.index
  )
}
```

Input:

```hcl
vpc_cidr = "10.0.0.0/16"
```

Generated CIDRs:

```text
10.0.0.0/24
10.0.1.0/24
10.0.2.0/24
```

This allows Terraform to calculate subnet ranges dynamically.

## Example 4: Using merge()

The `merge()` function combines multiple maps.

```hcl
variable "common_tags" {
  default = {
    Project = "Terraform"
    Owner   = "DevOps"
  }
}

variable "environment_tags" {
  default = {
    Environment = "Production"
  }
}

locals {
  final_tags = merge(
    var.common_tags,
    var.environment_tags
  )
}
```

Use the combined tags:

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  tags = local.final_tags
}
```

If two maps contain the same key, the later map's value takes precedence.

## Example 5: Using format()

```hcl
locals {
  instance_name = format(
    "%s-%s-server",
    var.environment,
    var.application
  )
}
```

If:

```hcl
environment = "prod"
application = "web"
```

Result:

```text
prod-web-server
```

---

# 11. Using Locals for Code Optimization

## What are Locals?

Local values allow us to assign a name to an expression and reuse it within the same module.

Example:

```hcl
locals {
  project_name = "terraform-project"
  environment  = "production"
  common_name  = "${local.project_name}-${local.environment}"
}
```

Use locals:

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = local.common_name
  }
}
```

Advantages:

- Avoid repeating expressions.
- Centralize common calculations.
- Improve readability.
- Make configurations easier to maintain.

**Important:** Locals are not input variables. They are calculated values inside a module.

---

# 12. Calling Scripts Using templatefile()

The `templatefile()` function reads a template file and replaces placeholders with provided values.

This is useful for generating EC2 user-data scripts dynamically.

### Step 1: Create a template

File: `templates/userdata.sh.tftpl`

```bash
#!/bin/bash

dnf update -y

dnf install nginx -y

echo "Welcome to ${environment} environment" \
  > /usr/share/nginx/html/index.html

systemctl enable nginx
systemctl start nginx
```

### Step 2: Use templatefile() in Terraform

```hcl
resource "aws_instance" "web" {

  ami           = var.ami_id
  instance_type = var.instance_type

  user_data = templatefile(
    "${path.module}/templates/userdata.sh.tftpl",
    {
      environment = var.environment
    }
  )

  tags = {
    Name = "${var.environment}-server"
  }
}
```

### Step 3: Declare variable

```hcl
variable "environment" {
  type = string
}
```

### Step 4: Pass value

```hcl
environment = "production"
```

Terraform renders the template with the value:

```bash
echo "Welcome to production environment"
```

**Important:** In Terraform template files, `${...}` represents Terraform interpolation. Escape shell expressions that need to remain literal, such as Bash `${HOME}`, using `$${HOME}`.

---

# 13. Terraform Code Optimization – Common Best Practices

1. Use reusable modules for VPC, EC2, security groups and other infrastructure components.
2. Use variables instead of hardcoding configuration values.
3. Use locals for repeated expressions.
4. Use `for_each` for resources with meaningful stable keys.
5. Use `count` for simple repeated resources.
6. Use functions such as `merge()`, `lookup()` and `cidrsubnet()`.
7. Use `templatefile()` for reusable scripts.
8. Keep provider, variables, resources and outputs logically organized.
9. Use remote state and appropriate state locking for team environments.
10. Avoid unnecessary provisioners.
11. Use data sources to discover existing infrastructure.
12. Validate and format Terraform configurations before deployment.

---

# 14. Interview Questions

### Q1. What is Terraform target apply?

It applies changes to a selected resource or module using the `-target` option.

### Q2. What is Terraform target destroy?

It targets a selected resource or module for destruction.

### Q3. Should we use target apply regularly?

No. It is primarily a troubleshooting and exceptional recovery mechanism.

### Q4. What is local-exec?

A provisioner that executes commands on the machine running Terraform.

### Q5. What is remote-exec?

A provisioner that executes commands on a remote machine.

### Q6. What is EC2 user data?

A mechanism to pass initialization scripts or configuration to an EC2 instance during launch.

### Q7. What is the difference between local-exec and remote-exec?

Local-exec executes on the Terraform runner. Remote-exec executes on a remote machine.

### Q8. What is templatefile()?

A Terraform function that renders a template file using supplied variable values.

### Q9. What is the use of merge()?

It combines multiple maps into one map.

### Q10. What is the difference between count and for_each?

Count creates resource instances using numeric indexes. For_each creates instances using map keys or set members.

### Q11. What are locals?

Locals are named expressions that can be reused within a Terraform module.

### Q12. What is cidrsubnet()?

A function that calculates smaller subnet CIDR blocks from a parent network CIDR.

---

# 15. Practical Assignment

## Target Operations

- [ ] Create an EC2 instance.
- [ ] Apply changes to the EC2 using `-target`.
- [ ] Target a resource inside a module.
- [ ] Target one instance created with count.
- [ ] Destroy one targeted EC2 instance.
- [ ] Run a normal Terraform plan after targeted operations.

## Script Execution

- [ ] Create an EC2 instance with user data.
- [ ] Install Nginx using a shell script.
- [ ] Execute a local script using local-exec.
- [ ] Copy a script using file provisioner.
- [ ] Execute a remote script using remote-exec.
- [ ] Generate user data with templatefile().

## Terraform Optimization

- [ ] Create multiple subnets using count.
- [ ] Create multiple subnets using for_each.
- [ ] Generate subnet CIDRs using cidrsubnet().
- [ ] Use merge() to combine tags.
- [ ] Use locals for common values.
- [ ] Use templatefile() for reusable scripts.
- [ ] Create reusable Terraform modules.

---

# 16. Final Revision

| Topic | Main purpose |
|---|---|
| Target Apply | Apply changes to selected resources |
| Target Destroy | Target selected resources for destruction |
| User Data | Initialize EC2 during launch |
| Local-exec | Execute commands locally |
| Remote-exec | Execute commands remotely |
| File Provisioner | Copy files to remote machines |
| templatefile() | Render reusable templates |
| count | Create repeated resource instances |
| for_each | Create resources using keys |
| length() | Count collection elements |
| cidrsubnet() | Calculate subnet CIDRs |
| merge() | Combine maps |
| locals | Reuse calculated values |
| data sources | Retrieve existing infrastructure |

**Final takeaway:**

Terraform is not just about creating AWS resources. It also supports resource targeting, dynamic configuration, reusable modules, functions, templates and infrastructure initialization.

A good DevOps engineer should understand when to use Terraform itself, when to use cloud-init/user data, and when to hand configuration management over to tools such as Ansible.