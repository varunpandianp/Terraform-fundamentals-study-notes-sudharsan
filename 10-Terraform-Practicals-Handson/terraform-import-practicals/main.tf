resource "aws_instance" "webserver-from-import" {

  ami                                  = "ami-0045c877f25366354"
  instance_type                        = "t2.micro"
  tags                                 = {
    "Name" = "test123"


  }



}