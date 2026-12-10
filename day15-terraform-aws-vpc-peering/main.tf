resource "aws_vpc" "main" {
  cidr_block           = var.primary_vpc_cidr
  provider             = aws.primary
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "Main vpc ${var.primary}"
  }
}

resource "aws_vpc" "secondary" {
  cidr_block           = var.secondery_vpc_cidr
  provider             = aws.secondery
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Secondery vpc ${var.secondery}"
  }
}
