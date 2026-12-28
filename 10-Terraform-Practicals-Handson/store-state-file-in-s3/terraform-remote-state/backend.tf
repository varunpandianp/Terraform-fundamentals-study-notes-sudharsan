terraform {

  backend "s3" {

    bucket = "terraform-s3-bucket-practicals"

    key = "dev/terraform.tfstate"

    region = "us-west-2"

    encrypt = true

    use_lockfile = true

  }
}