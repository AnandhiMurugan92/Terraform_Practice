
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

# S3 native locking

# terraform {
#   backend "s3" {
#     bucket       = "anandhi-terraform-demo-123456"
#     key          = "dev/terraform.tfstate"
#     region       = "us-east-1"
#     encrypt      = true
#     use_lockfile = true
#   }
# }