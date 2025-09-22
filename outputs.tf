###############################################
# Outputs
###############################################

# Networking
output "vpc_id" {
  description = "The ID of the created VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "wp_subnet_ids" {
  description = "IDs of the web application subnets"
  value       = aws_subnet.wp[*].id
}

output "db_subnet_ids" {
  description = "IDs of the database subnets"
  value       = aws_subnet.db[*].id
}

# EC2
output "wpserver1_private_ip" {
  description = "Private IP address of the web server instance"
  value       = aws_instance.wpserver1.private_ip
}

output "wpserver1_id" {
  description = "EC2 instance ID of the web server"
  value       = aws_instance.wpserver1.id
}

# RDS
output "rds_endpoint" {
  description = "Connection endpoint for the RDS instance"
  value       = aws_db_instance.postgres.endpoint
}

output "rds_identifier" {
  description = "Identifier of the RDS instance"
  value       = aws_db_instance.postgres.id
}

# ALB
# output "alb_dns_name" {
#  description = "DNS name of the Application Load Balancer"
#  value       = aws_lb.alb.dns_name
#}

#output "alb_arn" {
#  description = "ARN of the Application Load Balancer"
#  value       = aws_lb.alb.arn
#}

# Route53
# output "app_domain_name" {
#  description = "Domain name of the application as set in Route53"
#  value       = aws_route53_record.app_dns.fqdn
# }
