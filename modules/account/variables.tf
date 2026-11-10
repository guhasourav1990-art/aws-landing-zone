variable "accounts" {
  description = "Accounts to vend, keyed by account name."
  type = map(object({
    email       = string
    ou          = string
    environment = string
    purpose     = string
    owner       = string
  }))

  validation {
    condition     = alltrue([for a in values(var.accounts) : contains(["dev", "stage", "prod", "shared"], a.environment)])
    error_message = "environment must be one of dev, stage, prod, shared."
  }
}

variable "ou_ids" {
  description = "OU name => id, from the organization module."
  type        = map(string)
}

variable "default_tags" {
  type    = map(string)
  default = {}
}
