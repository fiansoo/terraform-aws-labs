terraform {
  backend "s3" {
    bucket       = "aws-s3-state-bucket-123"
    key          = "dev/terraform.tfstate"
    region       = "eu-north-1"
    use_lockfile = true
    encrypt      = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "eu-north-1"
}

resource "aws_s3_bucket" "example" {
  bucket_prefix = "my-tf-test-"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}
