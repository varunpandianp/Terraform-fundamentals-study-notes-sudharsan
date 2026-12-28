
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "bucket_name" {
  description = "terraform-s3-bucket-practicals"
  type        = string
}

variable "noncurrent_version_expiration_days" {
  description = "Retention period for old object versions"
  type        = number
  default     = 90
}
