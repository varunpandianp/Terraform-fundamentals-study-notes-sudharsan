resource "aws_instance" "data-block-instance" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnet.existing_subnet.id
  key_name               = "your-key-name"
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  tags = {
    Name = var.instance_name
  }
}
