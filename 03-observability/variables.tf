# Inputs for stage 3. Reusing the earlier identity values keeps the dashboard
# name and tags associated with the same participant deployment.

# The project name becomes part of the CloudWatch dashboard name.
variable "project_name" {
  description = "Short, lowercase name used for workshop resources."
  type        = string

  validation {
    condition     = length(var.project_name) <= 24 && can(regex("^[a-z0-9]+(?:-[a-z0-9]+)*$", var.project_name))
    error_message = "project_name must be at most 24 lowercase letters, numbers, and hyphens."
  }
}

# The owner tag identifies the participant responsible for the dashboard.
variable "owner" {
  description = "Participant name or handle used for resource tags."
  type        = string

  validation {
    condition     = trimspace(var.owner) != ""
    error_message = "owner must not be empty."
  }
}
