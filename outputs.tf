output "primary_transit_gateway_id" {
  description = "Resource ID of the primary region Transit Gateway"
  value       = aws_ec2_transit_gateway.primary.id
}

output "primary_transit_gateway_arn" {
  description = "ARN of the primary region Transit Gateway"
  value       = aws_ec2_transit_gateway.primary.arn
}

output "secondary_transit_gateway_id" {
  description = "Resource ID of the secondary region Transit Gateway"
  value       = aws_ec2_transit_gateway.secondary.id
}

output "secondary_transit_gateway_arn" {
  description = "ARN of the secondary region Transit Gateway"
  value       = aws_ec2_transit_gateway.secondary.arn
}

output "peering_attachment_id" {
  description = "Resource ID of the cross-region Transit Gateway peering attachment"
  value       = aws_ec2_transit_gateway_peering_attachment.primary_to_secondary.id
}

output "primary_prod_vpc_id" {
  description = "VPC ID of the primary region production workload VPC"
  value       = aws_vpc.primary_prod.id
}

output "secondary_dr_vpc_id" {
  description = "VPC ID of the secondary region disaster recovery VPC"
  value       = aws_vpc.secondary_dr.id
}
