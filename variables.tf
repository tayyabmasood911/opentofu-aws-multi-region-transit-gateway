variable "environment" {
  description = "Target deployment environment (production, staging, dev)"
  type        = string
  default     = "production"
}

variable "primary_region" {
  description = "Primary AWS region for Hub Transit Gateway"
  type        = string
  default     = "us-east-1"
}

variable "secondary_region" {
  description = "Secondary AWS region for Spoke/DR Transit Gateway"
  type        = string
  default     = "us-west-2"
}

variable "primary_tgw_asn" {
  description = "BGP Autonomous System Number (ASN) for Primary Transit Gateway"
  type        = number
  default     = 64512
}

variable "secondary_tgw_asn" {
  description = "BGP Autonomous System Number (ASN) for Secondary Transit Gateway"
  type        = number
  default     = 64513
}

variable "primary_vpc_cidr" {
  description = "CIDR block for the primary production workload VPC"
  type        = string
  default     = "10.100.0.0/16"
}

variable "primary_shared_vpc_cidr" {
  description = "CIDR block for the primary shared services VPC"
  type        = string
  default     = "10.101.0.0/16"
}

variable "secondary_vpc_cidr" {
  description = "CIDR block for the secondary disaster recovery VPC"
  type        = string
  default     = "10.200.0.0/16"
}

variable "secondary_analytics_vpc_cidr" {
  description = "CIDR block for the secondary analytics VPC"
  type        = string
  default     = "10.201.0.0/16"
}

variable "enable_flow_logs" {
  description = "Enable CloudWatch VPC and TGW Flow Logs"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Global resource tags applied to all infrastructure"
  type        = map(string)
  default = {
    Owner      = "Tayyab Masood"
    Repository = "opentofu-aws-multi-region-transit-gateway"
    Compliance = "PCI-DSS-ZeroTrust"
  }
}
