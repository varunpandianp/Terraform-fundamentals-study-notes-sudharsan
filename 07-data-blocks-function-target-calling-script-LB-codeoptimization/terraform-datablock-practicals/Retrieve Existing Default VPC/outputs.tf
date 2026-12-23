output "vpc_id" {
  value = data.aws_vpc.existing_vpc.id
}

output "vpc_cidr" {
  value = data.aws_vpc.existing_vpc.cidr_block
}

output "subnet_id" {
  value = data.aws_subnet.existing_subnet.id
}

output "ec2_instance_id" {
  value = aws_instance.data-block-instance.id
}

output "ec2_private_ip" {
  value = aws_instance.data-block-instance.private_ip
}