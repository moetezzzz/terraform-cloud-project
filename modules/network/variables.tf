variable "name_prefix" {
  type        = string
  description = "Prefix for resource names, e.g. cloud5-dev"
}

variable "vpc_cidr" {
  type        = string
  description = "IP range of the VPC"
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR block, e.g. 10.20.0.0/16."
  }
}

variable "azs" {
  type        = list(string)
  description = "Availability Zones to use (two)"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks of the public subnets, one per AZ"
}

variable "private_app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks of the private application subnets, one per AZ"
}

variable "private_db_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks of the private database subnets, one per AZ"
}