# ==============================================================================
# OpenTofu Multi-Region Transit Gateway Core Topology
# ==============================================================================

# Data source for AZs in primary region
data "aws_availability_zones" "primary" {
  provider = aws.primary
  state    = "available"
}

# Data source for AZs in secondary region
data "aws_availability_zones" "secondary" {
  provider = aws.secondary
  state    = "available"
}

# ------------------------------------------------------------------------------
# Primary Region Transit Gateway (us-east-1)
# ------------------------------------------------------------------------------
resource "aws_ec2_transit_gateway" "primary" {
  provider                        = aws.primary
  description                     = "Primary Hub Transit Gateway (${var.primary_region})"
  amazon_side_asn                 = var.primary_tgw_asn
  auto_accept_shared_attachments  = "disable"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"
  multicast_support               = "disable"

  tags = {
    Name = "tgw-${var.primary_region}-hub"
    Role = "PrimaryHub"
  }
}

# ------------------------------------------------------------------------------
# Secondary Region Transit Gateway (us-west-2)
# ------------------------------------------------------------------------------
resource "aws_ec2_transit_gateway" "secondary" {
  provider                        = aws.secondary
  description                     = "Secondary Hub Transit Gateway (${var.secondary_region})"
  amazon_side_asn                 = var.secondary_tgw_asn
  auto_accept_shared_attachments  = "disable"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"
  multicast_support               = "disable"

  tags = {
    Name = "tgw-${var.secondary_region}-hub"
    Role = "SecondaryHub"
  }
}

# ------------------------------------------------------------------------------
# Primary Region VPC 1: Production Workloads
# ------------------------------------------------------------------------------
resource "aws_vpc" "primary_prod" {
  provider             = aws.primary
  cidr_block           = var.primary_vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "vpc-${var.primary_region}-prod"
    Tier = "Production"
  }
}

resource "aws_subnet" "primary_prod_app" {
  count             = 2
  provider          = aws.primary
  vpc_id            = aws_vpc.primary_prod.id
  cidr_block        = cidrsubnet(var.primary_vpc_cidr, 4, count.index)
  availability_zone = data.aws_availability_zones.primary.names[count.index]

  tags = {
    Name = "subnet-${var.primary_region}-prod-app-${count.index + 1}"
    Tier = "Application"
  }
}

resource "aws_subnet" "primary_prod_tgw" {
  count             = 2
  provider          = aws.primary
  vpc_id            = aws_vpc.primary_prod.id
  cidr_block        = cidrsubnet(var.primary_vpc_cidr, 8, 240 + count.index)
  availability_zone = data.aws_availability_zones.primary.names[count.index]

  tags = {
    Name = "subnet-${var.primary_region}-prod-tgw-${count.index + 1}"
    Tier = "TransitGatewayAttachment"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "primary_prod" {
  provider           = aws.primary
  transit_gateway_id = aws_ec2_transit_gateway.primary.id
  vpc_id             = aws_vpc.primary_prod.id
  subnet_ids         = aws_subnet.primary_prod_tgw[*].id

  dns_support                                     = "enable"
  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name = "tgw-attachment-${var.primary_region}-prod"
  }
}

# ------------------------------------------------------------------------------
# Secondary Region VPC 1: Disaster Recovery Workloads
# ------------------------------------------------------------------------------
resource "aws_vpc" "secondary_dr" {
  provider             = aws.secondary
  cidr_block           = var.secondary_vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "vpc-${var.secondary_region}-dr"
    Tier = "DisasterRecovery"
  }
}

resource "aws_subnet" "secondary_dr_app" {
  count             = 2
  provider          = aws.secondary
  vpc_id            = aws_vpc.secondary_dr.id
  cidr_block        = cidrsubnet(var.secondary_vpc_cidr, 4, count.index)
  availability_zone = data.aws_availability_zones.secondary.names[count.index]

  tags = {
    Name = "subnet-${var.secondary_region}-dr-app-${count.index + 1}"
    Tier = "Application"
  }
}

resource "aws_subnet" "secondary_dr_tgw" {
  count             = 2
  provider          = aws.secondary
  vpc_id            = aws_vpc.secondary_dr.id
  cidr_block        = cidrsubnet(var.secondary_vpc_cidr, 8, 240 + count.index)
  availability_zone = data.aws_availability_zones.secondary.names[count.index]

  tags = {
    Name = "subnet-${var.secondary_region}-dr-tgw-${count.index + 1}"
    Tier = "TransitGatewayAttachment"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "secondary_dr" {
  provider           = aws.secondary
  transit_gateway_id = aws_ec2_transit_gateway.secondary.id
  vpc_id             = aws_vpc.secondary_dr.id
  subnet_ids         = aws_subnet.secondary_dr_tgw[*].id

  dns_support                                     = "enable"
  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name = "tgw-attachment-${var.secondary_region}-dr"
  }
}
