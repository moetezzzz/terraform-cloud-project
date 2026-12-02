variable "name_prefix" {
  type        = string
  description = "Prefix for resource names, e.g. cloud5-dev"
}

variable "app_role_name" {
  type        = string
  description = "IAM role of the application servers, which gets access to this bucket"
}

variable "noncurrent_version_days" {
  type        = number
  description = "Days before old object versions are deleted"
  default     = 30
}