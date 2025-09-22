terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = var.aws_region
}

# ==============================
# VPC + Networking
# ==============================
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "main-vpc"
  }
}

resource "aws_subnet" "public" {
  count             = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  map_public_ip_on_launch = true
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "public-${count.index}"
  }
}

resource "aws_subnet" "wp" {
  count             = length(var.wp_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.wp_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "wp-${count.index}"
  }
}

resource "aws_subnet" "db" {
  count             = length(var.db_subnet_cidrs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.db_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = {
    Name = "db-${count.index}"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "main-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name = "public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# ==============================
# Security Groups
# ==============================
resource "aws_security_group" "ec2_sg" {
  vpc_id = aws_vpc.main.id
  name   = "ec2-sg"

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "db_sg" {
  vpc_id = aws_vpc.main.id
  name   = "db-sg"

  ingress {
    description     = "Allow PostgreSQL"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==============================
# SSH key generation
# ==============================

# Generate a new SSH key pair
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Create an AWS key pair from the generated public key
resource "aws_key_pair" "generated" {
  key_name   = "wpserver1-key"
  public_key = tls_private_key.ssh_key.public_key_openssh
}


# ==============================
# EC2 Instance
# ==============================
resource "aws_instance" "wpserver1" {
  ami           = var.instance_ami
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  key_name = aws_key_pair.generated.key_name

  root_block_device {
    volume_size = var.instance_volume_size
  }

  tags = {
    Name = var.instance_hostname
  }
}

# ==============================
# Free Tier Option: Elastic IP
# ==============================
resource "aws_eip" "wpserver1_eip" {
  count    = var.use_alb ? 0 : 1
  instance = aws_instance.wpserver1.id
  domain   = "vpc"
}

# ==============================
# Load Balancer (Optional)
# ==============================
resource "aws_lb" "app" {
  count              = var.use_alb ? 1 : 0
  name               = "app-lb"
  internal           = false
  load_balancer_type = "application"
  subnets            = aws_subnet.public[*].id
  security_groups    = [aws_security_group.ec2_sg.id]
}

resource "aws_lb_target_group" "app_tg" {
  count    = var.use_alb ? 1 : 0
  name     = "app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
}

resource "aws_lb_target_group_attachment" "app_tg_attachment" {
  count            = var.use_alb ? 1 : 0
  target_group_arn = aws_lb_target_group.app_tg[0].arn
  target_id        = aws_instance.wpserver1.id
  port             = 80
}

resource "aws_lb_listener" "app_listener" {
  count             = var.use_alb ? 1 : 0
  load_balancer_arn = aws_lb.app[0].arn
  port              = var.alb_listener_port
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg[0].arn
  }
}

# ==============================
# RDS PostgreSQL
# ==============================
resource "aws_db_subnet_group" "db_subnet" {
  name       = "db-subnet-group"
  subnet_ids = aws_subnet.db[*].id
}

resource "aws_db_instance" "postgres" {
  identifier             = var.db_name
  engine                 = "postgres"
  engine_version         = var.db_engine_version
  instance_class         = var.db_instance_class
  username               = var.db_username
  password               = var.db_password
  allocated_storage      = var.db_allocated_storage
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet.name
  skip_final_snapshot    = true
  multi_az               = false # Free Tier only allows single AZ
}

# ==============================
# Route53 (Optional)
# ==============================
resource "aws_route53_zone" "main" {
  count = var.use_route53 ? 1 : 0
  name  = "example.com"
}

resource "aws_route53_record" "app" {
  count   = var.use_route53 ? 1 : 0
  zone_id = aws_route53_zone.main[0].id
  name    = "app.example.com"
  type    = "A"

  alias {
    name                   = aws_lb.app[0].dns_name
    zone_id                = aws_lb.app[0].zone_id
    evaluate_target_health = true
  }
}

# ==============================
# Outputs
# ==============================
output "ec2_public_ip" {
  value       = var.use_alb ? null : aws_eip.wpserver1_eip[0].public_ip
  description = "Direct access via Elastic IP (Free Tier mode)"
}

output "alb_dns_name" {
  value       = var.use_alb ? aws_lb.app[0].dns_name : null
  description = "Load Balancer DNS (Production mode)"
}

output "ssh_private_key_pem" {
  description = "Private key to SSH into wpserver1"
  value       = tls_private_key.ssh_key.private_key_pem
  sensitive   = true
}

