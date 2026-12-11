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

resource "aws_vpc_peering_connection" "primary_to_secondery" {
  provider    = aws.primary
  vpc_id      = aws_vpc.main.id
  peer_vpc_id = aws_vpc.secondery.id
  peer_region = var.secondery
  auto_accept = false
  tags = {
    Name        = "primary-to-secondary-peering"
    Side        = "requester"
    Project     = "day15-terraform-aws-vpc-peering"
    ManagedBy   = "terraform"
    Environment = "lab"
  }
}

resource "aws_vpc_peering_connection_accepter" "secondery_accepter" {
  provider                      = aws.secondery
  vpc_vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondery.id
  auto_accept                   = true
  tags = {
    Name        = "secondery_to_primary-peering"
    Side        = "requester"
    Project     = "day15-terraform-aws-vpc-peering"
    ManagedBy   = "terraform"
    Environment = "lab"
  }
}


resource "aws_route" "primary_to_secondery" {
  provider                  = aws.primary
  route_table_id            = aws_route_table.primary_route
  destination_cidr_block    = var.secondery_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondery
  depends_on                = [aws_vpc_peering_connection_accpeter.secondery_accepter]
}

resource "aws_route" "secondery_to_primary" {
  provider                  = aws.secondery
  route_table_id            = aws_route_table.secondery_route
  destination_cidr_block    = var.primary_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondery
  depends_on                = [aws_vpc_peering_connection_accpeter.secondery_accepter]
}

# Security Group for Primary VPC EC2 instance
resource "aws_security_group" "primary_sg" {
  provider    = aws.primary
  name        = "primary-vpc-sg"
  description = "Security group for Primary VPC instance"
  vpc_id      = aws_vpc.primary.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP from Secondary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.secondery_vpc_cidr]
  }

  ingress {
    description = "All traffic from Secondary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.secondery_vpc_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Primary-VPC-SG"
    Environment = "Demo"
  }
}

# Security Group for Secondary VPC EC2 instance
resource "aws_security_group" "secondary_sg" {
  provider    = aws.secondary
  name        = "secondary-vpc-sg"
  description = "Security group for Secondary VPC instance"
  vpc_id      = aws_vpc.secondary.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP from Primary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  ingress {
    description = "All traffic from Primary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Secondary-VPC-SG"
    Environment = "Demo"
  }
}

# EC2 Instance in Primary VPC
resource "aws_instance" "primary_instance" {
  provider               = aws.primary
  ami                    = data.aws_ami.primary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.primary_subnet.id
  vpc_security_group_ids = [aws_security_group.primary_sg.id]
  key_name               = var.primary_key_name

  user_data = local.primary_user_data

  tags = {
    Name        = "Primary-VPC-Instance"
    Environment = "Demo"
    Region      = var.primary_region
  }

  depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}

# EC2 Instance in Secondary VPC
resource "aws_instance" "secondary_instance" {
  provider               = aws.secondary
  ami                    = data.aws_ami.secondary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.secondery_subnet.id
  vpc_security_group_ids = [aws_security_group.secondary_sg.id]
  key_name               = var.secondary_key_name

  user_data = local.secondary_user_data

  tags = {
    Name        = "Secondary-VPC-Instance"
    Environment = "Demo"
    Region      = var.secondary_region
  }

  depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}
