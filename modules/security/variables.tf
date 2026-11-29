variable "name_prefix" {
  type        = string
  description = "Prefix for resource names, e.g. cloud5-dev"
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC where the security groups are created"
}

variable "app_port" {
  type        = number
  description = "Port the web application listens on"
  default     = 80
}

variable "db_port" {
  type        = number
  description = "Port of the database (3306 for MySQL)"
  default     = 3306
}