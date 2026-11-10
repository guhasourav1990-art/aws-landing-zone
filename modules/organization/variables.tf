variable "top_level_ous" {
  description = "Top-level OU names, keyed by a stable id used by child_ous."
  type        = map(string)
  default = {
    security       = "Security"
    infrastructure = "Infrastructure"
    workloads      = "Workloads"
    sandbox        = "Sandbox"
  }
}

variable "child_ous" {
  description = "Child OUs: name => key of the top-level OU that holds it."
  type        = map(string)
  default = {
    "Platform-Dev"   = "infrastructure"
    "Platform-Stage" = "infrastructure"
    "Platform-Prod"  = "infrastructure"
    "Products-Dev"   = "workloads"
    "Products-Stage" = "workloads"
    "Products-Prod"  = "workloads"
  }

  validation {
    condition     = alltrue([for parent in values(var.child_ous) : contains(keys(var.top_level_ous), parent)])
    error_message = "Every child OU must point at a key that exists in top_level_ous."
  }
}

variable "service_access_principals" {
  description = "AWS services allowed to operate across the organization."
  type        = list(string)
  default = [
    "ram.amazonaws.com",
    "ipam.amazonaws.com",
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "guardduty.amazonaws.com",
    "securityhub.amazonaws.com",
    "sso.amazonaws.com",
  ]
}

variable "enable_ram_sharing" {
  description = "Turn on resource sharing across the organization."
  type        = bool
  default     = true
}
