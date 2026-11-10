variable "name" {
  type = string
}

variable "home_region" {
  description = "Region whose pools VPCs allocate from."
  type        = string
}

variable "operating_regions" {
  description = "Regions IPAM manages. Include the home region and any disaster-recovery region."
  type        = list(string)
}

variable "top_cidr" {
  description = "The organization-wide private range. Example only: 10.0.0.0/8 is a placeholder."
  type        = string
  default     = "10.0.0.0/8"
}

variable "environment_cidrs" {
  description = "Environment => range carved from the top pool. Non-overlapping, sized for growth."
  type        = map(string)
  default = {
    dev   = "10.16.0.0/12"
    stage = "10.32.0.0/12"
    prod  = "10.48.0.0/12"
  }
}

variable "share_with" {
  description = "Environment => platform account id (or OU arn) that may allocate from that pool."
  type        = map(string)
  default     = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
