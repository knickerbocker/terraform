###############################################
# AWS Region
###############################################
aws_region = "us-east-1"

###############################################
# Networking
###############################################
vpc_cidr            = "10.1.0.0/16"
public_subnet_cidrs = ["10.1.0.0/24", "10.1.1.0/24"]
wp_subnet_cidrs     = ["10.1.2.0/24", "10.1.3.0/24"]
db_subnet_cidrs     = ["10.1.4.0/24", "10.1.5.0/24"]

###############################################
# EC2 Instance
###############################################
instance_type      = "t3.micro"   # Free Tier eligible
instance_ami       = "ami-0fd3ac4abb734302a" # Free Tier Red Hat
instance_hostname  = "wpserver1"
instance_volume_size = 20

###############################################
# RDS PostgreSQL
###############################################
db_instance_class   = "db.t3.micro"   # Free Tier eligible
db_engine_version   = "11"
db_name             = "rds1"
db_username         = "admincoalfire"
db_password         = "ExamplePassword123!"
db_allocated_storage = 20

###############################################
# ALB Settings
###############################################
alb_listener_port = 80  #80 works in free testing so far, switch to 443 for full example

###############################################
# MODE SELECTION
# Choose one of the following profiles
###############################################

# -------------------------------
# Free Tier Mode (EC2 + Elastic IP)
# -------------------------------
use_alb     = false
use_route53 = false

# -------------------------------
# Production Mode (ALB + Route53)
# Uncomment below if you want ALB/DNS
# -------------------------------
# use_alb     = true
# use_route53 = true
