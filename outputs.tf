# -------------------------------------------------------
# Root Module Outputs
# -------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.alb.alb_arn
}

output "alb_sg_id" {
  description = "Security Group ID for the ALB"
  value       = module.security_groups.alb_sg_id
}

output "app_sg_id" {
  description = "Security Group ID for the App servers"
  value       = module.security_groups.app_sg_id
}

output "db_sg_id" {
  description = "Security Group ID for the Database"
  value       = module.security_groups.db_sg_id
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = module.autoscaling.asg_name
}
