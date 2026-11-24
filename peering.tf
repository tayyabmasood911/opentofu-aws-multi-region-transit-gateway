# ==============================================================================
# Cross-Region Transit Gateway Peering & Interconnect
# ==============================================================================

# Current AWS Account ID
data "aws_caller_identity" "current" {
  provider = aws.primary
}

# ------------------------------------------------------------------------------
# 1. Initiator: Peering Attachment Request from Primary (us-east-1)
# ------------------------------------------------------------------------------
resource "aws_ec2_transit_gateway_peering_attachment" "primary_to_secondary" {
  provider = aws.primary

  peer_account_id         = data.aws_caller_identity.current.account_id
  peer_region             = var.secondary_region
  peer_transit_gateway_id = aws_ec2_transit_gateway.secondary.id
  transit_gateway_id      = aws_ec2_transit_gateway.primary.id

  tags = {
    Name = "tgw-peering-${var.primary_region}-to-${var.secondary_region}"
    Side = "Requester"
  }
}

# ------------------------------------------------------------------------------
# 2. Accepter: Accept Peering Attachment in Secondary (us-west-2)
# ------------------------------------------------------------------------------
resource "aws_ec2_transit_gateway_peering_attachment_accepter" "secondary_accept" {
  provider                      = aws.secondary
  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.primary_to_secondary.id

  tags = {
    Name = "tgw-peering-accepter-${var.secondary_region}"
    Side = "Accepter"
  }
}
