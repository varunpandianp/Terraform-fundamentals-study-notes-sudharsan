data "aws_vpc" "existing_vpc" {
  id = "vpc-id"
  #default = true
}

data "aws_subnet" "existing_subnet" {
  id = "you-subnet-id"

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing_vpc.id]
  }
}