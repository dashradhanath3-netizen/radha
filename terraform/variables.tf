variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short name used to prefix resource names"
  type        = string
  default     = "prodapp"
}

variable "environment" {
  description = "Environment name (prod, staging, dev)"
  type        = string
  default     = "prod"
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to spread across (>= 2 for HA)"
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Use one NAT GW for all AZs (cheaper) instead of one per AZ (HA)"
  type        = bool
  default     = true
}

variable "admin_cidr" {
  description = "Your public IP in CIDR form, allowed to SSH the bastion. e.g. 1.2.3.4/32"
  type        = string
  default     = "0.0.0.0/0" # CHANGE THIS to your /32 before applying
}

# ---------------------------------------------------------------------------
# Application / compute
# ---------------------------------------------------------------------------
variable "app_port" {
  description = "Port the container listens on"
  type        = number
  default     = 3000
}

variable "instance_type" {
  description = "EC2 instance type for the app tier"
  type        = string
  default     = "t3.small"
}

variable "asg_min_size" {
  type    = number
  default = 2
}

variable "asg_max_size" {
  type    = number
  default = 4
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

variable "cpu_target_value" {
  description = "Target average CPU % for the scaling policy"
  type        = number
  default     = 50
}

# ---------------------------------------------------------------------------
# Database (RDS MySQL)
# ---------------------------------------------------------------------------
variable "db_engine_version" {
  type    = string
  default = "8.0"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_allocated_storage" {
  type    = number
  default = 20
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_username" {
  type    = string
  default = "appuser"
}

variable "db_multi_az" {
  description = "Enable Multi-AZ standby for the database"
  type        = bool
  default     = true
}
