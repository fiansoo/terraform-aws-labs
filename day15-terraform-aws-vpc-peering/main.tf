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
  vpc_id                  = aws_vpc.secondery.id
  cidr_block              = var.secondery_vpc_cidr
  availability_zone       = data.aws_availability_zones.secondery.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "Secondery-subnet-${var.primary}"
  }
}

resource "aws_internet_gateway" "primary_gw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "Main-gw-${var.primary}"
  }
}

resource "aws_internet_gateway" "secondery_gw" {
  vpc_id = aws_vpc.secondery.id
  tags = {
    Name = "Secondery-gw-${var.primary}"
  }
}

resource "aws_route_table" "primary_route" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.primary_gw.id
  }
  tags = {
    Name = "Main-route-${var.primary}"
  }

}

resource "aws_route_table" "secondery_route" {
  vpc_id = aws_vpc.secondery.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.secondery_gw.id
  }
  tags = {
    Name = "Secondery-route-${var.secondery}"
  }
}

resource "aws_route_table_association" "main_rta" {
  provider       = aws.primary
  subnet_id      = aws_subnet.primary_subnet.id
  route_table_id = aws_route_table.primary_route.id
}

resource "aws_route_table_association" "secondery_rta" {
  provider       = aws.secondery
  subnet_id      = aws_subnet.secondery_subnet.id
  route_table_id = aws_route_table.secondery_route.id
}
