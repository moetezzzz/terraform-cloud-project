output "alb_dns_name" {
  description = "URL of the load balancer"
  value       = module.load_balancer.alb_dns_name
}

output "db_endpoint" {
  description = "Database address (private)"
  value       = module.database.db_endpoint
}

output "assets_bucket" {
  description = "Name of the assets bucket"
  value       = module.storage.bucket_name
}