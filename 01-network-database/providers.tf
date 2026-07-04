# Stage 1 provider configuration. Every `.tf` file in this directory shares
# these Terraform, provider, region, and tagging settings.
terraform {
  # Accept patch/minor updates while preventing an unreviewed Terraform 2.x upgrade.
  required_version = ">= 1.9.8, < 2.0.0"

  required_providers {
    # The AWS provider creates the network and database resources.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    # The random provider creates the workshop database password.
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Keep the workshop in one known region so commands, links, and metrics agree.
provider "aws" {
  region = "us-east-1"

  # Default tags apply to supported AWS resources for ownership and cleanup.
  default_tags {
    tags = {
      Owner      = var.owner
      Service    = "muyu-invoice-workshop"
      Automation = "terraform"
      Project    = var.project_name
    }
  }
}
