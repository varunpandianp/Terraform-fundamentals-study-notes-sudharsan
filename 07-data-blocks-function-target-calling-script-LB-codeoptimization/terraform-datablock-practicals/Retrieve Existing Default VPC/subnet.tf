resource "aws_subnet" "public_subnet" {
  vpc_id     = data.aws_vpc.existing_vpc.id
  cidr_block = "10.0.3.0/24"

  tags = {
    Name = "public-subnet"
  }
}