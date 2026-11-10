variable "name" {
  description = "VPC name, for example platform-dev."
  type        = string
}

variable "cidr_block" {
  description = "VPC range. In real use, allocate it from IPAM (see the ipam module) instead of choosing by hand."
  type        = string
}

variable "private_subnets" {
  description = "Key => zone and range. Keys must be stable; they become resource addresses."
  type = map(object({
    az   = string
    cidr = string
  }))
}

variable "public_subnets" {
  description = "Optional subnets for load balancers and NAT. Leave empty for a fully private VPC."
  type = map(object({
    az   = string
    cidr = string
  }))
  default = {}
}

variable "nat_gateway_mode" {
  description = "none, single (one NAT, cheapest) or per-az (one NAT per public subnet, resilient)."
  type        = string
  default     = "single"

  validation {
    condition     = contains(["none", "single", "per-az"], var.nat_gateway_mode)
    error_message = "nat_gateway_mode must be none, single or per-az."
  }
}

variable "share_with" {
  description = "Label => account id or OU arn that may use the private subnets."
  type        = map(string)
  default     = {}
}

variable "flow_log_bucket_arn" {
  description = "S3 bucket arn in the log-archive account. Null disables flow logs (acceptable only for throwaway environments)."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
