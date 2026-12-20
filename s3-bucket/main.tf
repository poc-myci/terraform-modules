# A private bucket. The app chooses a name, and the platform decides everything else.
terraform {
  required_version = ">= 1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "platform" {
  description = "What the platform knows about the app. Always pass var.platform"
  type        = object({ app = string, environment = string, prefix = string })
}

variable "name" {
  description = "What the bucket is for, such as uploads"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,28}[a-z0-9])?$", var.name))
    error_message = "Use at most 30 lowercase letters, digits and dashes."
  }
}

resource "aws_s3_bucket" "this" {
  bucket = "${var.platform.prefix}-${var.name}" # the app's role can reach only buckets with this prefix
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration { status = "Enabled" }
}

output "arn" { value = aws_s3_bucket.this.arn }
output "name" { value = aws_s3_bucket.this.id }
