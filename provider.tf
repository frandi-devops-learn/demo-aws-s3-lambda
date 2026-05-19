terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.32.1"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Primary provider for all resources
provider "aws" {
  region = var.aws_region
  alias  = "primary"
}

# ACM must be created in us-east-1 for CloudFront
provider "aws" {
  region = "us-east-1"
  alias  = "us_east_1"
}

locals {
  common_tags = {
    Project     = "demo-photo-upload"
    Environment = "UAT"
    Managedby   = "Terraform"
    Owner       = "DevOps Team"
  }
}