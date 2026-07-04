# Stage 2 provider configuration. It deliberately matches stage 1 so all
# resources use the same Terraform range, AWS provider, region, and tags.
terraform {
  # Accept patch/minor updates while preventing an unreviewed Terraform 2.x upgrade.
  required_version = ">= 1.9.8, < 2.0.0"

  required_providers {
    # The AWS provider creates the load balancer, IAM, ECS, and logging resources.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Stage 1 and stage 2 must use the same region because they share a VPC.
provider "aws" {
  region = "us-east-1"

  # Default tags identify ownership and make workshop cleanup easier to verify.
  default_tags {
    tags = {
      Owner      = var.owner
      Service    = "muyu-invoice-workshop"
      Automation = "terraform"
      Project    = var.project_name
    }
  }
}
