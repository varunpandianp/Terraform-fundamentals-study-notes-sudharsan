variable "usernames" {
  description = "Usernames to create in SSM Parameter Store"

  type = map(string)
}

variable "passwords" {
  description = "Passwords for SSM SecureString parameters"

  type      = map(string)
  sensitive = true
}