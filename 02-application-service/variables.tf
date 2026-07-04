# Inputs for stage 2. `project_name` and `owner` must match stage 1 so resource
# names, tags, and remote-state references describe one workshop deployment.

# The project name becomes part of the ALB, ECS, IAM, and log-group names.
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

# The prepared public image avoids spending workshop time on a local image build.
variable "image_uri" {
  description = "Public Linux/amd64 container image deployed to ECS."
  type        = string

  validation {
    condition     = startswith(var.image_uri, "ghcr.io/") && strcontains(var.image_uri, ":")
    error_message = "image_uri must be a tagged GHCR image."
  }
}

# Participants change this value from 1 to 2 to demonstrate declarative scaling.
variable "desired_count" {
  description = "Number of ECS tasks to run; set 1 initially and 2 for the scaling exercise."
  type        = number

  validation {
    condition     = var.desired_count >= 1 && var.desired_count == floor(var.desired_count)
    error_message = "desired_count must be a whole number of at least 1."
  }
}
