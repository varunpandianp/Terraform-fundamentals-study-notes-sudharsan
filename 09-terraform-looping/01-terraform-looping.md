# Terraform Loops – Count and For Each

## 1. What Is Looping in Terraform?

Looping means repeating a block of Terraform configuration to create multiple resources using a single resource definition.

Normally, if we want to create three EC2 instances, we might write three separate resource blocks.

### Without looping

```hcl
resource "aws_instance" "server1" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "server-1"
  }
}

resource "aws_instance" "server2" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "server-2"
  }
}

resource "aws_instance" "server3" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "server-3"
  }
}
```

### Problems

- Repeated code.
- Difficult to maintain.
- If we need to change the instance type, we must update multiple resource blocks.
- Not scalable when creating many resources.

Terraform provides two important meta-arguments:

1. `count`
2. `for_each`

These allow us to create multiple instances of the same resource block.

---

## 2. Terraform Count

`count` is a meta-argument used to create multiple instances of a resource or module.

It uses a number to decide how many instances Terraform should create.

### Syntax

```hcl
resource "resource_type" "resource_name" {
  count = 3

  # Resource configuration
}
```

Terraform creates three instances.

### Example 1: Create three EC2 instances

```hcl
resource "aws_instance" "server" {
  count = 3

  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "server-${count.index + 1}"
  }
}
```

### Explanation

```hcl
count = 3
```

Creates three EC2 instances.

```hcl
count.index
```

Returns the index of each resource instance.

Terraform indexes start from zero.

| Instance | count.index | Generated name |
|---|---:|---|
| First | 0 | server-1 |
| Second | 1 | server-2 |
| Third | 2 | server-3 |

Expected resource addresses:

```text
aws_instance.server[0]
aws_instance.server[1]
aws_instance.server[2]
```

### Example 2: Use a variable for count

`variables.tf`

```hcl
variable "instance_count" {
  description = "Number of EC2 instances"
  type        = number
}
```

`terraform.tfvars`

```hcl
instance_count = 3
```

`main.tf`

```hcl
resource "aws_instance" "server" {
  count = var.instance_count

  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"

  tags = {
    Name = "server-${count.index + 1}"
  }
}
```

Now you can change the number of instances from `terraform.tfvars`.

For example:

```hcl
instance_count = 5
```

Terraform will plan to create five instances.

### Example 3: Create multiple IAM users using count

```hcl
variable "user_count" {
  type    = number
  default = 3
}

resource "aws_iam_user" "users" {
  count = var.user_count

  name = "devops-user-${count.index + 1}"
}
```

Expected users:

```text
devops-user-1
devops-user-2
devops-user-3
```

### When should we use count?

Use `count` when:

- You want to create a specific number of identical resources.
- Resources have similar configurations.
- You don't need meaningful individual keys.
- You want to enable or disable a resource using a condition.
- You want to create a fixed number of instances.

---

## 3. Terraform For Each

`for_each` is a meta-argument used to create multiple resources from a map or a set of strings.

Unlike `count`, which uses numeric indexes, `for_each` uses meaningful keys.

### Syntax

```hcl
resource "resource_type" "resource_name" {
  for_each = var.items

  # Resource configuration
}
```

Terraform creates one resource instance for each element.

### Example 1: Create multiple IAM users using for_each

`main.tf`

```hcl
variable "user_names" {
  type = set(string)
}

resource "aws_iam_user" "users" {
  for_each = var.user_names

  name = each.value
}
```

`terraform.tfvars`

```hcl
user_names = [
  "sudharsan",
  "varun",
  "devops"
]
```

Expected IAM users:

```text
sudharsan
varun
devops
```

### Understand each.key and each.value

For a set of strings:

```hcl
user_names = [
  "sudharsan",
  "varun",
  "devops"
]
```

Both `each.key` and `each.value` refer to the individual string.

For a map, they have different meanings.

### Example 2: For each using a map

`variables.tf`

```hcl
variable "users" {
  type = map(string)
}
```

`terraform.tfvars`

```hcl
users = {
  user1 = "sudharsan"
  user2 = "varun"
  user3 = "devops"
}
```

`main.tf`

```hcl
resource "aws_iam_user" "users" {
  for_each = var.users

  name = each.value
}
```

### Explanation

| each.key | each.value |
|---|---|
| user1 | sudharsan |
| user2 | varun |
| user3 | devops |

Expected resource addresses:

```text
aws_iam_user.users["user1"]
aws_iam_user.users["user2"]
aws_iam_user.users["user3"]
```

### Example 3: Create multiple S3 buckets

```hcl
variable "bucket_names" {
  type = set(string)
}

resource "aws_s3_bucket" "buckets" {
  for_each = var.bucket_names

  bucket = each.value
}
```

`terraform.tfvars`

```hcl
bucket_names = [
  "devops-project-dev-12345",
  "devops-project-test-12345",
  "devops-project-prod-12345"
]
```

Terraform creates one S3 bucket per set element.

Note: S3 bucket names must be globally unique, so use names that are not already taken.

---

## 4. For Each Using a Map of Objects

In real-world Terraform projects, different resources may need different configuration values.

For example, three EC2 instances may need different instance types and names.

We can use a map of objects.

`variables.tf`

```hcl
variable "instances" {
  type = map(object({
    instance_type = string
    instance_name = string
  }))
}
```

`terraform.tfvars`

```hcl
instances = {
  web = {
    instance_type = "t2.micro"
    instance_name = "web-server"
  }

  app = {
    instance_type = "t2.small"
    instance_name = "app-server"
  }

  db = {
    instance_type = "t2.medium"
    instance_name = "db-server"
  }
}
```

`main.tf`

```hcl
resource "aws_instance" "servers" {
  for_each = var.instances

  ami           = "ami-xxxxxxxx"
  instance_type = each.value.instance_type

  tags = {
    Name = each.value.instance_name
  }
}
```

### How it works

| Key | Instance type | Instance name |
|---|---|---|
| web | t2.micro | web-server |
| app | t2.small | app-server |
| db | t2.medium | db-server |

Terraform creates three EC2 instances with different configurations.

---

## 5. Difference Between Count and For Each

This is one of the most important Terraform interview questions.

| Feature | Count | For Each |
|---|---|---|
| Input | Number | Map or set of strings |
| Identification | Numeric index | Meaningful key |
| Reference | `count.index` | `each.key`, `each.value` |
| Resource address | `server[0]` | `server["web"]` |
| Different configurations | Possible, but less convenient | Easy using map of objects |
| Best use | Identical resources | Named or individually configured resources |
| Stability | Index-based | Key-based |
| Adding/removing middle element | Can shift indexes for list-driven configurations | Existing keys remain stable |

### Important practical difference

Suppose we initially create three users.

Using count:

```hcl
user_names = [
  "varun",
  "sudharsan",
  "devops"
]
```

Resource addresses:

```text
aws_iam_user.users[0]
aws_iam_user.users[1]
aws_iam_user.users[2]
```

Now remove the second user:

```hcl
user_names = [
  "varun",
  "devops"
]
```

The index of the third user changes from `[2]` to `[1]`.

Terraform may plan to destroy and recreate resources because the positional identity changed. The exact result depends on the resource arguments and provider behavior.

Using for_each:

```hcl
users = {
  varun     = "varun"
  sudharsan = "sudharsan"
  devops    = "devops"
}
```

Resource addresses:

```text
aws_iam_user.users["varun"]
aws_iam_user.users["sudharsan"]
aws_iam_user.users["devops"]
```

Remove `sudharsan`:

```hcl
users = {
  varun  = "varun"
  devops = "devops"
}
```

Terraform removes only:

```text
aws_iam_user.users["sudharsan"]
```

The other two resource addresses remain unchanged.

### When to choose which?

Use `count`:

- Create 3 identical EC2 instances.
- Create a resource only when a Boolean variable is true.
- Create a fixed number of similar resources.

Use `for_each`:

- Create IAM users with names.
- Create S3 buckets with environment names.
- Create subnets with different CIDR blocks.
- Create EC2 instances with different configurations.
- Manage resources with meaningful identities.

---

## 6. Conditional Creation Using Count

A useful pattern is creating a resource only when a condition is true.

Example:

```hcl
variable "create_instance" {
  type    = bool
  default = true
}

resource "aws_instance" "server" {
  count = var.create_instance ? 1 : 0

  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"
}
```

### Explanation

```hcl
count = var.create_instance ? 1 : 0
```

If `create_instance = true`, Terraform creates one EC2 instance.

If `create_instance = false`, Terraform creates zero instances.

This is a common use case for optional resources.

---

## 7. Terraform For Expressions vs For Each

These two concepts are related but not the same.

### For Each

Creates multiple resource instances.

```hcl
resource "aws_iam_user" "users" {
  for_each = toset(["varun", "devops"])

  name = each.value
}
```

### For Expression

Transforms a collection into another value.

```hcl
variable "users" {
  type = list(string)
}

locals {
  uppercase_users = [
    for user in var.users : upper(user)
  ]
}
```

Input:

```hcl
users = ["varun", "devops"]
```

Output:

```text
["VARUN", "DEVOPS"]
```

Remember:

- `for_each` creates resource instances.
- `for` expressions transform collections into values.
- `count` creates instances based on a numeric quantity.

---

# HANDS-ON PRACTICAL

## 8. Practical: Store Username and Password in AWS Systems Manager Parameter Store Using For Each

### Objective

Create multiple username and password parameters in AWS Systems Manager Parameter Store using Terraform `for_each`.

We will store application credentials as SSM parameters.

Example:

| Parameter | Value | Type |
|---|---|---|
| `/devops/dev/username` | devuser | String |
| `/devops/dev/password` | Supplied password | SecureString |
| `/devops/prod/username` | produser | String |
| `/devops/prod/password` | Supplied password | SecureString |

Important security point:

Do not hardcode real passwords in `terraform.tfvars`, source code or GitHub. Use sensitive variables for a lab and understand that sensitive Terraform values can still be present in state. For production, prefer a dedicated secrets-management solution and tightly restrict state access.

### Step 1: Folder structure

```text
terraform-foreach-ssm-parameters/
│
├── provider.tf
├── variables.tf
├── terraform.tfvars
├── main.tf
├── outputs.tf
└── .gitignore
```

### Step 2: Configure AWS provider

`provider.tf`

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

### Step 3: Declare variables

`variables.tf`

```hcl
variable "parameters" {
  description = "Username and password parameters"
  type = map(object({
    value = string
    type  = string
  }))

  sensitive = true
}
```

### Step 4: Provide parameter values

`terraform.tfvars`

```hcl
parameters = {
  dev_username = {
    value = "devuser"
    type  = "String"
  }

  dev_password = {
    value = "replace-with-lab-password"
    type  = "SecureString"
  }

  prod_username = {
    value = "produser"
    type  = "String"
  }

  prod_password = {
    value = "replace-with-another-lab-password"
    type  = "SecureString"
  }
}
```

Use example-only passwords for the learning lab. Do not commit this file if it contains credentials.

### Step 5: Create SSM parameters using for_each

`main.tf`

```hcl
resource "aws_ssm_parameter" "credentials" {
  for_each = var.parameters

  name = "/devops/${each.key}"
  type = each.value.type

  value = each.value.value

  tags = {
    Environment = "devops-practical"
    ManagedBy   = "Terraform"
  }
}
```

### Understand the code

```hcl
for_each = var.parameters
```

Terraform creates one SSM parameter for each key in the map.

```hcl
each.key
```

Returns the map key.

Example:

```text
dev_username
dev_password
prod_username
prod_password
```

```hcl
each.value.value
```

Returns the parameter value.

```hcl
each.value.type
```

Returns the parameter type, either `String` or `SecureString`.

### Step 6: Outputs

`outputs.tf`

```hcl
output "parameter_names" {
  description = "Created SSM parameter names"

  value = {
    for key, parameter in aws_ssm_parameter.credentials :
    key => parameter.name
  }
}
```

This output displays parameter names, not password values.

### Step 7: Execute Terraform

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

### Step 8: Verify in AWS Console

Open:

AWS Console → Systems Manager → Parameter Store

You should see:

```text
/devops/dev_username
/devops/dev_password
/devops/prod_username
/devops/prod_password
```

The password parameters should have type `SecureString`.

### Step 9: Verify using AWS CLI

List parameters:

```bash
aws ssm describe-parameters \
  --region us-west-2
```

Get username:

```bash
aws ssm get-parameter \
  --name "/devops/dev_username" \
  --region us-west-2
```

Get a password as decrypted plaintext only when necessary and authorized:

```bash
aws ssm get-parameter \
  --name "/devops/dev_password" \
  --with-decryption \
  --region us-west-2
```

Avoid printing decrypted passwords in shared terminals, logs or CI/CD output.

### Step 10: Cleanup

```bash
terraform destroy
```

This deletes the SSM parameters created by this practical.

---

## 9. Important SSM Security Concepts

### String vs SecureString

| Parameter type | Purpose |
|---|---|
| String | Stores ordinary configuration values |
| StringList | Stores comma-separated values |
| SecureString | Encrypts parameter values using AWS KMS |

### Why SecureString?

Password values should not be stored as ordinary String parameters.

SecureString uses AWS KMS encryption to protect parameter values at rest.

However, Terraform state can contain the supplied value. Marking a Terraform variable as `sensitive` hides it in many CLI displays but does not automatically remove it from state.

For real production secrets, consider retrieving secret values at runtime from a dedicated secrets manager instead of managing them as Terraform resource arguments.

---

## 10. Hands-on Tasks

### Task 1: Count

Create five IAM users using `count`.

Requirements:

- Use a variable named `user_count`.
- Set the default value to 5.
- Use `count.index` to generate unique usernames.
- Display the created usernames using outputs.

### Task 2: For Each

Create three S3 buckets using `for_each`.

Requirements:

- Use a set of bucket names.
- Use `each.value`.
- Add an environment tag.
- Display the bucket IDs using outputs.

### Task 3: For Each with Map of Objects

Create three EC2 instances with different configurations.

Requirements:

- Use a map of objects.
- Each instance should have its own instance type.
- Each instance should have its own Name tag.
- Use `each.key` and `each.value`.

### Task 4: Parameter Store

Create four SSM parameters.

Requirements:

- Two usernames as String.
- Two passwords as SecureString.
- Use `for_each`.
- Use a map of objects.
- Display parameter names without exposing password values.

---

## 11. Common Errors and Troubleshooting

### Error 1: Invalid for_each argument

Possible reason:

Terraform cannot determine the keys of the collection before resource creation.

Solution:

Use a map with keys known during planning.

### Error 2: Duplicate resource names

Possible reason:

The generated resource names are not unique.

Solution:

Ensure each map key or set element is unique.

### Error 3: Changing count indexes

Possible reason:

Removing an element from a list changes the numeric positions of later elements.

Solution:

Use `for_each` when resources need stable named identities.

### Error 4: AWS AccessDeniedException

Possible reason:

The Terraform AWS identity does not have sufficient IAM permissions.

For the SSM practical, check permissions such as:

- `ssm:PutParameter`
- `ssm:DeleteParameter`
- `ssm:DescribeParameters`
- `ssm:GetParameter`

For SecureString, check the relevant KMS permissions as well.

### Error 5: ParameterAlreadyExists

Possible reason:

The parameter already exists in AWS and is not managed by this Terraform resource.

Solution:

Check the existing parameter and either use a unique name or import it into Terraform state if it should be managed.

---

## 12. Interview Questions

**Q1. What is count in Terraform?**

Count is a meta-argument that creates multiple instances of a resource based on a numeric value.

**Q2. What is for_each?**

For_each creates multiple instances of a resource using a map or set of strings.

**Q3. What is count.index?**

It returns the zero-based numeric index of a resource instance created using count.

**Q4. What is each.key?**

It returns the current key of a map or set element used by for_each.

**Q5. What is each.value?**

It returns the corresponding value for the current for_each element.

**Q6. Can we use for_each with a list?**

Not directly. Convert a list of unique strings to a set using `toset()` or use a map.

**Q7. Which is better for creating multiple IAM users?**

For_each is generally better when each user has a meaningful name or distinct configuration.

**Q8. Which is better for creating five identical EC2 instances?**

Count is appropriate when they are interchangeable and you need a fixed quantity.

**Q9. What happens when you remove an item from a for_each map?**

Terraform plans to destroy the resource associated with that removed key, while other keys retain their resource addresses.

**Q10. What is the difference between for_each and for expression?**

For_each creates resource instances. A for expression transforms a collection into another value.

---

## 13. Final Learning Summary

| Topic | Key takeaway |
|---|---|
| count | Creates resources using a numeric quantity |
| count.index | Provides a numeric resource index |
| for_each | Creates resources using map or set keys |
| each.key | Provides the current key |
| each.value | Provides the current value |
| for expression | Transforms collections |
| Conditional count | Creates zero or one resource based on a condition |
| Map of objects | Supports different configurations for each resource |
| SSM String | Stores ordinary configuration values |
| SSM SecureString | Encrypts parameter values using KMS |

### Final takeaway

Use `count` when you need a number of similar resources.

Use `for_each` when you need multiple resources identified by meaningful keys or with different configurations.

In production Terraform projects, `for_each` is often preferred for named infrastructure because resource identity is based on stable keys rather than numeric positions.