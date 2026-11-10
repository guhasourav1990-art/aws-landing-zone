variable "name" {
  description = "Short name, for example platform-dev."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique bucket name."
  type        = string
}

variable "organization_id" {
  description = "AWS Organization id (o-xxxxxxxxxx). Only members may access state."
  type        = string
}

variable "pipeline_role_arns" {
  description = "Roles assumed by Terraform pipelines that may read and write state."
  type        = list(string)

  validation {
    condition     = length(var.pipeline_role_arns) > 0
    error_message = "Name at least one pipeline role; an empty list would lock everyone out."
  }
}

variable "noncurrent_version_days" {
  description = "How long old state versions are kept for recovery."
  type        = number
  default     = 90
}

variable "tags" {
  type    = map(string)
  default = {}
}
