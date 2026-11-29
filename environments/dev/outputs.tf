output "alb_dns_name" {
  description = "URL of the load balancer"
  value       = module.load_balancer.alb_dns_name
}