# Inputs for stage 1. Participants set these values in `terraform.tfvars`,
# copied from `terraform.tfvars.example` rather than editing this file.

# The project name becomes part of resource names and links all three stages.
variable "project_name" {
  description = "Short, lowercase name used for workshop resources."
  type        = string

  validation {
    condition     = length(var.project_name) <= 24 && can(regex("^[a-z0-9]+(?:-[a-z0-9]+)*$", var.project_name))
    error_message = "project_name must be at most 24 lowercase letters, numbers, and hyphens."
  }
}

# The owner tag identifies the participant responsible for the resources.
variable "owner" {
  description = "Participant name or handle used for resource tags."
  type        = string

  validation {
    condition     = trimspace(var.owner) != ""
    error_message = "owner must not be empty."
  }
}

# This address range contains every subnet created in the workshop VPC.
variable "vpc_cidr" {
  description = "IPv4 CIDR for the workshop VPC."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR."
  }
}

# The ALB and ECS tasks use one public subnet in each Availability Zone.
variable "public_subnet_cidrs" {
  description = "Two public subnet CIDRs in separate availability zones."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 2 && alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "public_subnet_cidrs must contain exactly two valid IPv4 CIDRs."
  }
}

# RDS uses two isolated subnets so it has no direct route to the internet.
variable "database_subnet_cidrs" {
  description = "Two isolated database subnet CIDRs in separate availability zones."
  type        = list(string)

  validation {
    condition     = length(var.database_subnet_cidrs) == 2 && alltrue([for cidr in var.database_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "database_subnet_cidrs must contain exactly two valid IPv4 CIDRs."
  }
}
