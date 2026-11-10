variable "region" {
  type    = string
  default = "us-east-1"
}

variable "organization_id" {
  description = "Placeholder-shaped organization id."
  type        = string
  default     = "o-exampleorg1"
}

variable "products_ou_arn" {
  description = "ARN of this environment's products OU. Placeholder-shaped."
  type        = string
  default     = "arn:aws:organizations::999999999999:ou/o-exampleorg1/ou-ex00-products1"
}

variable "pipeline_role_arns" {
  description = "Roles that may use the state bucket."
  type        = list(string)
  default     = ["arn:aws:iam::111111111111:role/TerraformPipeline"]
}

variable "flow_log_bucket_arn" {
  description = "Log-archive bucket arn. Null in dev keeps the example cheap; stage and prod must set it."
  type        = string
  default     = null
}
