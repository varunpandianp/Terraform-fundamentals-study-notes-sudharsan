#For this practical, create a simple S3 bucket as a managed resource.

resource "aws_s3_bucket" "demo" {
  bucket = "varun-terraform-remote-statefile-demo-2026"

  tags = {
    Name        = "Terraform-Remote-State-Demo"
    Environment = "dev"
  }
}