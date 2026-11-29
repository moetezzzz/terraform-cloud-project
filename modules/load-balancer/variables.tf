variable "name_prefix" {
  type        = string
  description = "Prefix for resource names, e.g. cloud5-dev"
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "Public subnets where the load balancer is placed (one per AZ)"
}

variable "alb_sg_id" {
  type        = string
  description = "Security group attached to the load balancer"
}

variable "app_port" {
  type        = number
  description = "Port the application servers listen on"
  default     = 80
  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "health_check_path" {
  type        = string
  description = "URL path the health check requests on each server"
  default     = "/"
  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "health_check_path must start with /."
  }
}