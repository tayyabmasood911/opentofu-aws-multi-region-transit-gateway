# ==============================================================================
# Transit Gateway Route Tables, Associations & Cross-Region Static Routes
# ==============================================================================

# ------------------------------------------------------------------------------
# Primary Region (us-east-1) Route Tables
# ------------------------------------------------------------------------------
resource "aws_ec2_transit_gateway_route_table" "primary_spoke" {
  provider           = aws.primary
  transit_gateway_id = aws_ec2_transit_gateway.primary.id

  tags = {
    Name = "tgw-rt-${var.primary_region}-spoke"
  }
}

# Associate Prod VPC Attachment to Spoke Route Table
resource "aws_ec2_transit_gateway_route_table_association" "primary_prod" {
  provider                       = aws.primary
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.primary_prod.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.primary_spoke.id
}

# Route for Cross-Region Secondary Traffic via Peering
resource "aws_ec2_transit_gateway_route" "primary_to_secondary" {
  provider                       = aws.primary
  destination_cidr_block         = var.secondary_vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_peering_attachment.primary_to_secondary.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.primary_spoke.id

  depends_on = [aws_ec2_transit_gateway_peering_attachment_accepter.secondary_accept]
}

# ------------------------------------------------------------------------------
# Secondary Region (us-west-2) Route Tables
# ------------------------------------------------------------------------------
resource "aws_ec2_transit_gateway_route_table" "secondary_spoke" {
  provider           = aws.secondary
  transit_gateway_id = aws_ec2_transit_gateway.secondary.id

  tags = {
    Name = "tgw-rt-${var.secondary_region}-spoke"
  }
}

# Associate DR VPC Attachment to Spoke Route Table
resource "aws_ec2_transit_gateway_route_table_association" "secondary_dr" {
  provider                       = aws.secondary
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.secondary_dr.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.secondary_spoke.id
}

# Route for Cross-Region Primary Traffic via Peering
resource "aws_ec2_transit_gateway_route" "secondary_to_primary" {
  provider                       = aws.secondary
  destination_cidr_block         = var.primary_vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_peering_attachment.primary_to_secondary.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.secondary_spoke.id

  depends_on = [aws_ec2_transit_gateway_peering_attachment_accepter.secondary_accept]
}
