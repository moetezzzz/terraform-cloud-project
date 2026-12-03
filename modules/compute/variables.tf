variable "name_prefix" {
  type        = string
  description = "Prefix for resource names, e.g. cloud5-dev"
}

variable "private_app_subnet_ids" {
  type        = list(string)
  description = "Private subnets where the servers are launched (one per AZ)"
}

variable "app_sg_id" {
  type        = string
  description = "Security group attached to the servers"
}

variable "instance_profile_name" {
  type        = string
  description = "IAM instance profile attached to the servers"
}

variable "target_group_arn" {
  type        = string
  description = "Load balancer target group the servers register into"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
  validation {
    condition     = can(regex("^t3\\.", var.instance_type))
    error_message = "instance_type must be a t3 type (e.g. t3.micro) to control costs."
  }
}

variable "min_size" {
  type        = number
  description = "Minimum number of servers"
  default     = 2
  validation {
    condition     = var.min_size >= 2
    error_message = "min_size must be at least 2 for high availability."
  }
}

variable "max_size" {
  type        = number
  description = "Maximum number of servers"
  default     = 4
  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size must be greater than or equal to min_size."
  }
}

variable "db_host" {
  type        = string
  description = "Address of the RDS database used by the demo web application"
}

variable "db_name" {
  type        = string
  description = "Name of the database used by the demo web application"
  default     = "appdb"
}

variable "db_secret_arn" {
  type        = string
  description = "Secrets Manager secret holding the database credentials"
}

variable "aws_region" {
  type        = string
  description = "AWS region (used by the application to read the secret)"
}
