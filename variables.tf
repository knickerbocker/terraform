variable "aws_region" {}
variable "vpc_cidr" {}
variable "public_subnet_cidrs" { type = list(string) }
variable "wp_subnet_cidrs" { type = list(string) }
variable "db_subnet_cidrs" { type = list(string) }

variable "instance_type" {}
variable "instance_ami" {}
variable "instance_hostname" {}
variable "instance_volume_size" {}

variable "db_instance_class" {}
variable "db_engine_version" {}
variable "db_name" {}
variable "db_username" {}
variable "db_password" { sensitive = true }
variable "db_allocated_storage" {}

variable "alb_listener_port" {}
variable "use_alb" { type = bool }
variable "use_route53" { type = bool }

data "aws_availability_zones" "available" {}