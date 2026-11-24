provider "aws" {
  alias  = "primary"
  region = var.primary_region

  default_tags {
    tags = merge(
      var.common_tags,
      {
        Environment = var.environment
        Region      = var.primary_region
        ManagedBy   = "OpenTofu"
        Project     = "multi-region-transit-gateway"
      }
    )
  }
}

provider "aws" {
  alias  = "secondary"
  region = var.secondary_region

  default_tags {
    tags = merge(
      var.common_tags,
      {
        Environment = var.environment
        Region      = var.secondary_region
        ManagedBy   = "OpenTofu"
        Project     = "multi-region-transit-gateway"
      }
    )
  }
}
