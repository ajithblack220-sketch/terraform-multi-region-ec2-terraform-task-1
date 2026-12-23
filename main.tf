terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Mumbai provider
provider "aws" {
  region = "ap-south-1"
}

# Virginia provider
provider "aws" {
  alias  = "virginia"
  region = "us-east-1"
}

# Latest Amazon Linux 2023 - Mumbai
data "aws_ami" "mumbai" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Latest Amazon Linux 2023 - Virginia
data "aws_ami" "virginia" {
  provider    = aws.virginia
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Mumbai VPC
resource "aws_vpc" "mumbai" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Terraform-Mumbai-VPC"
  }
}

# Mumbai subnet
resource "aws_subnet" "mumbai" {
  vpc_id     = aws_vpc.mumbai.id
  cidr_block = "10.10.1.0/24"

  tags = {
    Name = "Terraform-Mumbai-Subnet"
  }
}

# Mumbai security group
resource "aws_security_group" "mumbai" {
  name        = "terraform-mumbai-sg"
  description = "Security group for Mumbai EC2"
  vpc_id      = aws_vpc.mumbai.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-Mumbai-SG"
  }
}

# Virginia VPC
resource "aws_vpc" "virginia" {
  provider             = aws.virginia
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "Terraform-Virginia-VPC"
  }
}

# Virginia subnet
resource "aws_subnet" "virginia" {
  provider          = aws.virginia
  vpc_id            = aws_vpc.virginia.id
  cidr_block        = "10.20.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Terraform-Virginia-Subnet"
  }
}

# Virginia security group
resource "aws_security_group" "virginia" {
  provider    = aws.virginia
  name        = "terraform-virginia-sg"
  description = "Security group for Virginia EC2"
  vpc_id      = aws_vpc.virginia.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-Virginia-SG"
  }
}

# Mumbai EC2 instance
resource "aws_instance" "mumbai" {
  ami                         = "ami-0c471f8bbadcf708b"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.mumbai.id
  vpc_security_group_ids      = [aws_security_group.mumbai.id]
  associate_public_ip_address = false

  tags = {
    Name = "Terraform-Mumbai-EC2"
  }
}

# Virginia EC2 instance
resource "aws_instance" "virginia" {
  provider                    = aws.virginia
  ami                         = data.aws_ami.virginia.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.virginia.id
  vpc_security_group_ids      = [aws_security_group.virginia.id]
  associate_public_ip_address = false

  tags = {
    Name = "Terraform-Virginia-EC2"
  }
}

# Outputs
output "mumbai_instance" {
  value = {
    id         = aws_instance.mumbai.id
    private_ip = aws_instance.mumbai.private_ip
    region     = "ap-south-1"
  }
}

output "virginia_instance" {
  value = {
    id         = aws_instance.virginia.id
    private_ip = aws_instance.virginia.private_ip
    region     = "us-east-1"
  }
}
