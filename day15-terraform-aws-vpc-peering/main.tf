resource "aws_vpc" "main" {
  cidr_block           = var.primary_vpc_cidr
  provider             = aws.primary
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "Main-vpc-${var.primary}"
  }
}

resource "aws_vpc" "secondery" {
  cidr_block           = var.secondery_vpc_cidr
  provider             = aws.secondery
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Secondery-vpc-${var.secondery}"
  }
}

resource "aws_subnet" "primary_subnet" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.primary_vpc_cidr
  availability_zone       = data.aws_availability_zones.primary.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "Main-subnet-${var.primary}"
  }
}

resource "aws_subnet" "secondery_subnet" {
  vpc_id            = aws_vpc.secondery.id
  cidr_block        = var.secondery_vpc_cidr
  availability_zone = data.aws_availability_zones.secondery.names[0]

  map_public_ip_on_launch = true

  tags = {
    Name = "Secondery-subnet-${var.primary}"
  }
}

