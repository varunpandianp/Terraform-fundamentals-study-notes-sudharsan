resource "aws_ssm_parameter" "usernames" {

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

resource "aws_ssm_parameter" "passwords" {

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