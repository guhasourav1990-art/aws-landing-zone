variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "policy_json" {
  description = "The policy document as JSON."
  type        = string

  validation {
    condition     = can(jsondecode(var.policy_json))
    error_message = "policy_json must be valid JSON."
  }
}

variable "targets" {
  description = "Where to attach: a label => OU, account or root id. Use labels you can read in a plan."
  type        = map(string)
}
