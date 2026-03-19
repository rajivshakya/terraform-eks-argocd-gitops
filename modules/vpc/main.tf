########################################
# LOCAL VALUES (ENVIRONMENT AWARE)
########################################
locals {
  env = terraform.workspace

  common_tags = {
    Environment = local.env
    Project     = var.project_name
  }
}

########################################
# VPC CREATION
########################################
resource "aws_vpc" "tcl_uk_vpc" {
  cidr_block = var.vpc_cidr

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-vpc"
  })
}

########################################
# INTERNET GATEWAY
########################################
resource "aws_internet_gateway" "tcl_uk_igw" {
  vpc_id = aws_vpc.tcl_uk_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-igw"
  })
}

########################################
# PUBLIC SUBNETS
########################################
resource "aws_subnet" "tcl_uk_public_sub" {
  count = length(var.public_subnets)

  vpc_id                  = aws_vpc.tcl_uk_vpc.id
  cidr_block              = var.public_subnets[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-public-${count.index}"

    # Required for EKS Public Load Balancer
    "kubernetes.io/role/elb" = "1"

    # Required for EKS Cluster Auto Discovery
    "kubernetes.io/cluster/${var.project_name}-${local.env}" = "shared"
  })
}

########################################
# PRIVATE SUBNETS
########################################
resource "aws_subnet" "tcl_uk_private_sub" {
  count = length(var.private_subnets)

  vpc_id            = aws_vpc.tcl_uk_vpc.id
  cidr_block        = var.private_subnets[count.index]
  availability_zone = var.azs[count.index]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-private-${count.index}"

    # Required for Internal Load Balancer
    "kubernetes.io/role/internal-elb" = "1"

    # Required for EKS Cluster Auto Discovery
    "kubernetes.io/cluster/${var.project_name}-${local.env}" = "shared"
  })
}

########################################
# ELASTIC IP FOR NAT
########################################
resource "aws_eip" "tcl_uk_eip" {
  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-eip"
  })
}

########################################
# NAT GATEWAY (Placed in Public Subnet)
########################################
resource "aws_nat_gateway" "tcl_uk_nat" {
  allocation_id = aws_eip.tcl_uk_eip.id
  subnet_id     = aws_subnet.tcl_uk_public_sub[0].id


  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-nat"
  })

  depends_on = [aws_internet_gateway.tcl_uk_igw]
}

########################################
# PUBLIC ROUTE TABLE
########################################
resource "aws_route_table" "tcl_uk_public_rt" {
  vpc_id = aws_vpc.tcl_uk_vpc.id

  # Internet access via IGW
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tcl_uk_igw.id
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-public-rt"
  })
}

########################################
# PRIVATE ROUTE TABLE
########################################
resource "aws_route_table" "tcl_uk_private_rt" {
  vpc_id = aws_vpc.tcl_uk_vpc.id

  # Internet access via NAT Gateway
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.tcl_uk_nat.id
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${local.env}-private-rt"
  })
}

########################################
# ROUTE TABLE ASSOCIATIONS (PUBLIC)
########################################
resource "aws_route_table_association" "public_assoc" {
  count = length(var.public_subnets)

  subnet_id      = aws_subnet.tcl_uk_public_sub[count.index].id
  route_table_id = aws_route_table.tcl_uk_public_rt.id
}

########################################
# ROUTE TABLE ASSOCIATIONS (PRIVATE)
########################################
resource "aws_route_table_association" "private_assoc" {
  count = length(var.private_subnets)

  subnet_id      = aws_subnet.tcl_uk_private_sub[count.index].id
  route_table_id = aws_route_table.tcl_uk_private_rt.id
}