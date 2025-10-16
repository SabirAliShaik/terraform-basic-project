provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "base-infrastructure-terraform" {
  cidr_block         = "10.0.0.0/16"
  enable_dns_support = true

  tags = {
    Name = "base-infrastructure-terraform"
  }
}

resource "aws_subnet" "public-subnet-terraform" {
  vpc_id            = aws_vpc.base-infrastructure-terraform.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "public-subnet-terraform"
  }
}

resource "aws_internet_gateway" "igw-terraform" {
  vpc_id = aws_vpc.base-infrastructure-terraform.id

  tags = {
    Name = "igw-terraform"
  }
}

resource "aws_route_table" "public-rt-terraform" {
  vpc_id = aws_vpc.base-infrastructure-terraform.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw-terraform.id
  }
  tags = {
    Name = "public-rt-terraform"
  }
}

resource "aws_route_table_association" "public-rt-assoc-terraform" {
  subnet_id      = aws_subnet.public-subnet-terraform.id
  route_table_id = aws_route_table.public-rt-terraform.id
}

resource "aws_security_group" "basic-infra-sg-terraform" {
  name        = "basic-infra-sg-terraform"
  description = "Allow SSH, HTTP, and HTTPS inbound & outbound traffic"
  vpc_id      = aws_vpc.base-infrastructure-terraform.id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "basic-infra-sg-terraform"
  }
}

resource "aws_instance" "ec2-terraform" {
  ami                         = "ami-0360c520857e3138f" # Ubuntu
  availability_zone           = "us-east-1a"
  instance_type               = "t2.micro"
  key_name                    = "aws-login"
  subnet_id                   = aws_subnet.public-subnet-terraform.id
  vpc_security_group_ids      = [aws_security_group.basic-infra-sg-terraform.id]
  associate_public_ip_address = true

  tags = {
    Name = "ec2-terraform"
  }
}
