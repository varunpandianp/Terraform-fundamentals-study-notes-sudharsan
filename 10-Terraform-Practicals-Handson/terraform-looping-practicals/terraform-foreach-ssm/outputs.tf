output "created_usernames" {

  description = "Created SSM username parameter names"

  value = {
    for user, parameter in aws_ssm_parameter.usernames :
    user => parameter.name
  }
}

output "created_password_parameters" {

  description = "Created SSM password parameter names"

  value = {
    for user, parameter in aws_ssm_parameter.passwords :
    user => parameter.name
  }
}