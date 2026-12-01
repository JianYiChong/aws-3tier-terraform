variable "project_name" {
  description = "Project prefix for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name (e.g. dev, prod)."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Two Availability Zones used across public, private app, and private DB subnets."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly 2 Availability Zones must be provided."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the 2 public subnets (ALB and free-tier NAT instance)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly 2 public subnet CIDRs must be provided."
  }
}

variable "private_app_subnet_cidrs" {
  description = "CIDR blocks for the 2 private application subnets (EC2 Auto Scaling Group)."
  type        = list(string)

  validation {
    condition     = length(var.private_app_subnet_cidrs) == 2
    error_message = "Exactly 2 private app subnet CIDRs must be provided."
  }
}

variable "private_db_subnet_cidrs" {
  description = "CIDR blocks for the 2 isolated private database subnets (RDS)."
  type        = list(string)

  validation {
    condition     = length(var.private_db_subnet_cidrs) == 2
    error_message = "Exactly 2 private DB subnet CIDRs must be provided."
  }
}

variable "enable_nat_instance" {
  description = "Whether to launch a free-tier t3.micro NAT instance for private app outbound internet."
  type        = bool
  default     = true
}

variable "nat_instance_type" {
  description = "EC2 instance type for the NAT instance (must stay Free Tier eligible)."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.nat_instance_type)
    error_message = "Only Free-Tier eligible t2.micro or t3.micro instance types are allowed."
  }
}
