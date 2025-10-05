# Creating a basic VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr_block   # CIDR block for our VPC (e.g. 10.0.0.0/16)
  enable_dns_support   = true                 # Enables DNS support in VPC
  enable_dns_hostnames = true                 # Enables the ability to use DNS names for resources in a VPC

  tags = {
    Name = var.vpc_name                       # Add a tag that includes the VPC name
  }
}

# Creating public subnets
resource "aws_subnet" "public" {
  count                   = length(var.public_subnets)
  # We create several subnets, the number is determined by the length of the public_subnets list
  vpc_id                  = aws_vpc.main.id              # We bind each subnet to the VPC created earlier
  cidr_block              = var.public_subnets[count.index]
  # CIDR block for a specific subnet from the public_subnets list
  availability_zone       = var.availability_zones[count.index] # We define availability zones for each subnet
  map_public_ip_on_launch = true                         # Automatically assigns public IP addresses to instances in a subnet

  tags = {
    Name = "${var.vpc_name}-public-subnet-${count.index + 1}"  # Subnet numbering tag
    "kubernetes.io/role/elb" = "1"
  }
}

# Creating private subnets
resource "aws_subnet" "private" {
  count             = length(var.private_subnets)
  # We create several private subnets, the number corresponds to the length of the private_subnets list
  vpc_id            = aws_vpc.main.id                     # Attach each private subnet to a VPC
  cidr_block        = var.private_subnets[count.index]    # CIDR block for a specific subnet from the private_subnets list
  availability_zone = var.availability_zones[count.index] # Defining availability zones for subnets

  tags = {
    Name = "${var.vpc_name}-private-subnet-${count.index + 1}"  # Tag for subnet with numbering
    "kubernetes.io/cluster/dev" = "shared"
  }
}

# Creating an Internet Gateway for Public Subnets
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id   # We bind the Internet Gateway to the VPC for Internet access

  tags = {
    Name = "${var.vpc_name}-igw"   # Internet Gateway Identification Tag
  }
}

## Creating an Elastic IP for a NAT instance
#resource "aws_eip" "nat_eip" {
#  tags = {
#    Name = "${var.vpc_name}-nat-eip"
#  }
#}

## Creating a NAT instance
#resource "aws_nat_gateway" "nat" {
#  allocation_id = aws_eip.nat_eip.id
#  subnet_id     = aws_subnet.public[0].id  # NAT Gateway повинен бути в публічній підмережі
#  tags = {
#    Name = "${var.vpc_name}-nat-gw"
#  }
#
#  depends_on = [aws_internet_gateway.igw]
#}