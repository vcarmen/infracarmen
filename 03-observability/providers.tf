# Stage 3 provider configuration. Matching the earlier stages keeps dashboard
# links and metric queries in the same AWS region as their resources.
terraform {
  # Accept patch/minor updates while preventing an unreviewed Terraform 2.x upgrade.
  required_version = ">= 1.9.8, < 2.0.0"

  required_providers {
    # The AWS provider creates the CloudWatch dashboard.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Dashboard widgets and their source resources all live in us-east-1.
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
