variable "home_region" {
  description = "Region for the management account's own resources."
  type        = string
  default     = "us-east-1"
}

variable "approved_regions" {
  description = "Regions that workloads may use. One primary plus one disaster-recovery region is a common start."
  type        = list(string)
  default     = ["us-east-1", "us-west-2"]
}
