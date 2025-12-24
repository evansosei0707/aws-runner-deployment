# DNS Module Variables

variable "domain_name" {
  description = "Primary domain name (e.g., my-projects-aws.site)"
  type        = string
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
