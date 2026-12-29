
# Terraform Practical – for_each with AWS SSM Parameter Store

**Filename:** `terraform-foreach-ssm.md`  
**Level:** Intermediate  
**Cloud:** AWS  
**Service:** AWS Systems Manager – Parameter Store  
**Terraform Concept:** for_each, Map, Variables, SecureString

---

# 1. Objective

Understand how to use Terraform `for_each` to create multiple parameters dynamically in AWS Systems Manager Parameter Store.

We will implement two practical examples.

| Example | Description | Resources |
|---|---|---:|
| Example 1 | Create 5 users with individual usernames and passwords | 10 |
| Example 2 | Create multiple application configuration parameters and secrets | 5 |

## What we will learn

1. Terraform `for_each`.
2. Map variables.
3. `each.key` and `each.value`.
4. AWS SSM Parameter Store.
5. String vs SecureString.
6. Terraform sensitive variables.
7. Write-only argument `value_wo`.
8. Terraform state management.
9. AWS CLI verification.

---

# 2. Prerequisites

Check Terraform:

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

Configure the AWS region.

For this practical, we use:

```text
Region: us-west-2 (Oregon)
```

Use the same region in Terraform and AWS Console.

---

# EXAMPLE 1 – CREATE 5 USERS AND 5 PASSWORDS USING for_each

# 3. Objective

Create five users in AWS SSM Parameter Store.

Each user should have:

- One username parameter.
- One individual password parameter.

Expected result: 10 SSM parameters.

## Expected architecture

```text
AWS SSM PARAMETER STORE
|
|-- /training/users/user01/username
|-- /training/users/user01/password
|
|-- /training/users/user02/username
|-- /training/users/user02/password
|
|-- /training/users/user03/username
|-- /training/users/user03/password
|
|-- /training/users/user04/username
|-- /training/users/user04/password
|
|-- /training/users/user05/username
`-- /training/users/user05/password
```

## 4. Project folder structure

```text
terraform-foreach-ssm/
|
|-- example-01-users/
|   |-- provider.tf
|   |-- variables.tf
|   |-- terraform.tfvars
|   |-- main.tf
|   |-- outputs.tf
|   `-- .gitignore
|
`-- example-02-app-config/
    |-- provider.tf
    |-- variables.tf
    |-- terraform.tfvars
    |-- main.tf
    |-- outputs.tf
    `-- .gitignore
```

Create folders:

```bash
mkdir terraform-foreach-ssm

cd terraform-foreach-ssm

mkdir example-01-users

mkdir example-02-app-config
```

## 5. Configure AWS Provider

Navigate:

```bash
cd example-01-users
```

Create `provider.tf`:

```hcl
terraform {
  required_version = ">= 1.11.0"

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

**Explanation:**

- `required_version`: Terraform version requirement.
- `required_providers`: AWS provider configuration.
- `provider`: Connects Terraform to AWS.
- `us-west-2`: Oregon region.

## 6. Create Variables

Create `variables.tf`:

```hcl
variable "usernames" {
  description = "Username values for each user"

  type = map(string)
}

variable "passwords" {
  description = "Individual passwords for each user"

  type      = map(string)
  sensitive = true
}
```

We use two maps.

**Username map:**

Contains the user identifiers and username values.

**Password map:**

Contains the same user identifiers and their individual passwords.

Important: The password map is marked sensitive. We use the non-sensitive username map as the `for_each` collection.

This avoids Terraform's restriction against using sensitive values directly as `for_each` keys.

## 7. Provide Variable Values

Create `terraform.tfvars`:

```hcl
usernames = {
  user01 = "admin"
  user02 = "developer"
  user03 = "tester"
  user04 = "devops"
  user05 = "sre"
}

passwords = {
  user01 = "ReplaceWithStrongPassword01!"
  user02 = "ReplaceWithStrongPassword02!"
  user03 = "ReplaceWithStrongPassword03!"
  user04 = "ReplaceWithStrongPassword04!"
  user05 = "ReplaceWithStrongPassword05!"
}
```

Use your own unique strong lab passwords.

**Security:** Never commit this file to GitHub. Although the password values are marked sensitive, the input file itself still contains plaintext passwords.

For production, use a secure secret-management process rather than storing passwords in plaintext variable files.

## 8. Create Username Parameters Using for_each

Create `main.tf`:

```hcl
resource "aws_ssm_parameter" "username" {

  for_each = var.usernames

  name = "/training/users/${each.key}/username"

  type = "String"

  value = each.value

  description = "Username for ${each.key}"

  tags = {
    Environment = "Training"
    ManagedBy   = "Terraform"
  }
}
```

### Understand each.key

```hcl
each.key
```

Returns the map key:

```text
user01
user02
user03
user04
user05
```

### Understand each.value

```hcl
each.value
```

Returns the associated username:

```text
admin
developer
tester
devops
sre
```

Terraform creates five username parameters.

## 9. Create Password Parameters Using for_each

Add this to the same `main.tf`:

```hcl
resource "aws_ssm_parameter" "password" {

  for_each = var.usernames

  name = "/training/users/${each.key}/password"

  type = "SecureString"

  value_wo = var.passwords[each.key]

  value_wo_version = 1

  description = "Password for ${each.key}"

  tags = {
    Environment = "Training"
    ManagedBy   = "Terraform"
  }
}
```

### Understand the important arguments

**for_each**

```hcl
for_each = var.usernames
```

Iterates over all five user identifiers.

**SecureString**

```hcl
type = "SecureString"
```

Encrypts the password using AWS KMS.

**value_wo**

```hcl
value_wo = var.passwords[each.key]
```

Gets the individual password associated with the current user.

For example:

```hcl
var.passwords["user01"]
```

Returns the password for user01.

**value_wo_version**

```hcl
value_wo_version = 1
```

This is the write-only value update version.

Increment it when you want Terraform to write a changed password again.

The `value_wo` argument requires Terraform 1.11 or later and a compatible AWS provider.

## 10. Configure Outputs

Create `outputs.tf`:

```hcl
output "created_usernames" {

  description = "Created username parameter names"

  value = {
    for user, parameter in aws_ssm_parameter.username :
    user => parameter.name
  }
}

output "created_password_parameters" {

  description = "Created password parameter names"

  value = {
    for user, parameter in aws_ssm_parameter.password :
    user => parameter.name
  }
}
```

We output parameter names only, not password values.

## 11. Execute Terraform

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

Plan:

```bash
terraform plan
```

Expected:

```text
Plan: 10 to add, 0 to change, 0 to destroy.
```

Apply:

```bash
terraform apply
```

Confirm:

```text
yes
```

## 12. Verify Terraform Resources

Run:

```bash
terraform state list
```

Expected:

```text
aws_ssm_parameter.password["user01"]
aws_ssm_parameter.password["user02"]
aws_ssm_parameter.password["user03"]
aws_ssm_parameter.password["user04"]
aws_ssm_parameter.password["user05"]

aws_ssm_parameter.username["user01"]
aws_ssm_parameter.username["user02"]
aws_ssm_parameter.username["user03"]
aws_ssm_parameter.username["user04"]
aws_ssm_parameter.username["user05"]
```

Total:

```text
5 Username Parameters
5 Password Parameters
-------------------------
10 SSM Parameters
```

## 13. Verify in AWS Console

Navigate:

```text
AWS Console
    |
    v
Systems Manager
    |
    v
Parameter Store
    |
    v
My Parameters
```

Verify the parameter names.

Example:

```text
/training/users/user01/username
/training/users/user01/password

/training/users/user02/username
/training/users/user02/password
```

Username parameter:

```text
Type: String
Value: admin
```

Password parameter:

```text
Type: SecureString
Value: ********
```

## 14. Verify Using AWS CLI

List all parameters:

```bash
aws ssm get-parameters-by-path \
  --path "/training/users/" \
  --recursive \
  --region us-west-2 \
  --query "Parameters[].{Name:Name,Type:Type}"
```

Retrieve a username:

```bash
aws ssm get-parameter \
  --name "/training/users/user01/username" \
  --region us-west-2
```

Retrieve a password:

```bash
aws ssm get-parameter \
  --name "/training/users/user01/password" \
  --with-decryption \
  --region us-west-2
```

Warning: The last command prints the decrypted password in the terminal. Do not share its output.

---

# EXAMPLE 2 – CREATE MULTIPLE APPLICATION CONFIGURATION PARAMETERS USING for_each

# 15. Objective

In this example, we will create application configuration parameters for a DevOps application.

Instead of creating user credentials, we will create application settings and secrets.

Example:

| Parameter | Value | Type |
|---|---|---|
| APP_ENV | development | String |
| APP_PORT | 8080 | String |
| DB_HOST | database.example.local | String |
| DB_USERNAME | appuser | String |
| DB_PASSWORD | Individual secret | SecureString |

Expected resources: 5 SSM parameters.

## 16. Project configuration

Navigate:

```bash
cd ../example-02-app-config
```

Create `provider.tf`:

```hcl
terraform {
  required_version = ">= 1.11.0"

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

## 17. Create Variables

Create `variables.tf`:

```hcl
variable "app_config" {

  description = "Application configuration values"

  type = map(string)
}

variable "app_secrets" {

  description = "Sensitive application configuration values"

  type      = map(string)
  sensitive = true
}
```

## 18. Provide Variable Values

Create `terraform.tfvars`:

```hcl
app_config = {
  APP_ENV       = "development"
  APP_PORT      = "8080"
  DB_HOST       = "database.example.local"
  DB_USERNAME   = "appuser"
}

app_secrets = {
  DB_PASSWORD = "ReplaceWithStrongDatabasePassword!"
}
```

The example password is a placeholder. Use a unique lab secret.

## 19. Create Application Configuration Parameters

Create `main.tf`:

```hcl
resource "aws_ssm_parameter" "app_config" {

  for_each = var.app_config

  name = "/myapp/config/${each.key}"

  type = "String"

  value = each.value

  description = "Application configuration: ${each.key}"

  tags = {
    Application = "MyApp"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}
```

This creates four normal String parameters.

## 20. Create Application Secret Parameters

Add this to `main.tf`:

```hcl
resource "aws_ssm_parameter" "app_secrets" {

  for_each = var.app_secrets

  name = "/myapp/secrets/${each.key}"

  type = "SecureString"

  value_wo = each.value

  value_wo_version = 1

  description = "Application secret: ${each.key}"

  tags = {
    Application = "MyApp"
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}
```

This creates one encrypted database password parameter.

## 21. Configure Outputs

Create `outputs.tf`:

```hcl
output "application_config_parameters" {

  value = {
    for key, parameter in aws_ssm_parameter.app_config :
    key => parameter.name
  }
}

output "application_secret_parameters" {

  value = {
    for key, parameter in aws_ssm_parameter.app_secrets :
    key => parameter.name
  }
}
```

Only parameter names are displayed.

## 22. Execute Terraform

```bash
terraform init

terraform fmt

terraform validate

terraform plan

terraform apply
```

Expected:

```text
Plan: 5 to add, 0 to change, 0 to destroy.
```

Verify:

```bash
terraform state list
```

Expected:

```text
aws_ssm_parameter.app_config["APP_ENV"]
aws_ssm_parameter.app_config["APP_PORT"]
aws_ssm_parameter.app_config["DB_HOST"]
aws_ssm_parameter.app_config["DB_USERNAME"]

aws_ssm_parameter.app_secrets["DB_PASSWORD"]
```

## 23. Verify in AWS SSM Parameter Store

Expected architecture:

```text
SSM Parameter Store
|
|-- /myapp/config/
|    |-- APP_ENV
|    |-- APP_PORT
|    |-- DB_HOST
|    `-- DB_USERNAME
|
`-- /myapp/secrets/
     `-- DB_PASSWORD
```

The configuration parameters are String.

The database password is SecureString.

---

# 24. Terraform State and Security

Important difference:

| Argument | Behaviour |
|---|---|
| value | Stores the value in Terraform state |
| value_wo | Writes the value without storing it in state |
| sensitive = true | Redacts values in normal CLI output |
| SecureString | Encrypts the parameter value in AWS SSM |

**Important:** Sensitive variables and SecureString alone do not guarantee that secrets are absent from Terraform state.

Using `value_wo` avoids storing the password value in state.

However:

- The input `terraform.tfvars` file still contains plaintext passwords.
- Keep sensitive files out of Git.
- Protect access to your workstation and CI/CD logs.
- Use an appropriate secret-management solution in production.
- For customer-managed KMS encryption, configure the required KMS permissions.

## 25. Git Ignore Configuration

Create `.gitignore` in both practical folders or at the project root:

```gitignore
.terraform/

*.tfstate
*.tfstate.*

*.tfvars
*.tfvars.json

crash.log
crash.*.log
```

Never commit:

- AWS credentials.
- Passwords.
- Terraform state files.
- Sensitive variable files.

---

# 26. Troubleshooting

| Error | Reason | Solution |
|---|---|---|
| AccessDeniedException | Missing SSM IAM permissions | Check IAM policy |
| ParameterAlreadyExists | Parameter already exists | Check existing parameter or import it |
| InvalidParameterValue | Invalid parameter configuration | Verify parameter name and value |
| Unsupported argument value_wo | Older provider version | Upgrade provider and Terraform |
| KMS AccessDenied | Missing KMS permission | Check KMS policy and IAM permissions |
| Sensitive values used in for_each | Sensitive collection used as iteration keys | Iterate over a non-sensitive map |

Typical IAM permissions:

```text
ssm:PutParameter
ssm:GetParameter
ssm:GetParameters
ssm:GetParametersByPath
ssm:DeleteParameter
ssm:DescribeParameters
```

For customer-managed KMS keys, configure the appropriate KMS permissions as well.

---

# 27. Hands-on Assignment

## Example 1 – User and Password Creation

- [ ] Create five users using for_each.
- [ ] Create five individual username parameters.
- [ ] Create five individual password parameters.
- [ ] Store usernames as String.
- [ ] Store passwords as SecureString.
- [ ] Use each.key and each.value.
- [ ] Verify all ten parameters in AWS.
- [ ] Verify using AWS CLI.
- [ ] Run terraform state list.

## Example 2 – Application Configuration

- [ ] Create APP_ENV parameter.
- [ ] Create APP_PORT parameter.
- [ ] Create DB_HOST parameter.
- [ ] Create DB_USERNAME parameter.
- [ ] Create DB_PASSWORD as SecureString.
- [ ] Verify all five parameters in SSM.
- [ ] Understand the difference between String and SecureString.

## Additional challenge

Add one more user to Example 1.

```hcl
user06 = "monitoring"
```

Add a corresponding password entry.

Run:

```bash
terraform plan
```

Expected:

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

Why only two resources?

Because one new user requires:

1. One username parameter.
2. One password parameter.

---

# 28. Interview Questions and Answers

### Q1. What is for_each in Terraform?

`for_each` is a Terraform meta-argument used to create multiple resource instances from a map or set of strings.

### Q2. What is each.key?

It returns the current map key.

### Q3. What is each.value?

It returns the value associated with the current key.

### Q4. What is the difference between count and for_each?

| count | for_each |
|---|---|
| Uses numeric indexes | Uses map keys or set values |
| References `[0]`, `[1]` | References `["user01"]` |
| Useful for similar indexed resources | Useful for uniquely identified resources |

### Q5. What is SecureString?

SecureString is an SSM Parameter Store parameter type that encrypts its value using AWS KMS.

### Q6. What is the difference between String and SecureString?

String stores ordinary configuration values. SecureString encrypts sensitive parameter values.

### Q7. What is value_wo?

It is a write-only argument that sends a value to AWS without storing that value in Terraform state.

### Q8. Why use value_wo_version?

It provides a version indicator for triggering updates to write-only values.

### Q9. What happens when we add a sixth user?

Terraform creates two additional resources: one username parameter and one password parameter.

### Q10. What happens when we remove a user from the map?

Terraform plans to destroy the two corresponding parameters.

### Q11. Can we use a sensitive map directly with for_each?

No. Terraform requires the for_each collection to be non-sensitive because its keys are exposed in resource addresses.

### Q12. How can we protect passwords in Terraform?

Use SecureString in SSM, write-only arguments where supported, sensitive input handling, restricted IAM permissions and secure secret-management practices.

---

# 29. Final Learning Summary

After completing these two practicals, you should understand:

1. Creating multiple resources using for_each.
2. Using map variables in Terraform.
3. Understanding each.key and each.value.
4. Creating username and password parameters separately.
5. Storing secrets using SecureString.
6. Using value_wo to avoid storing secret values in state.
7. Creating application configuration parameters.
8. Verifying resources using AWS CLI and Console.
9. Understanding Terraform state and secret security.

---

# 30. Next Practical

**Terraform for_each with AWS Infrastructure**

Topics:

1. Create five EC2 instances using for_each.
2. Give each instance a different name.
3. Use different instance types.
4. Configure Dev and Prod environments.
5. Create multiple security groups.
6. Combine for_each with Terraform modules.
7. Understand resource dependencies.
8. Troubleshoot resource replacement and state changes.
