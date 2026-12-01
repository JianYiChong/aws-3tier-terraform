variable "aws_region" {
  description = "AWS region for all dev infrastructure."
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Project prefix for resource names and tags."
  type        = string
  default     = "northstar"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the dev VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Two Availability Zones for the dev VPC."
  type        = list(string)
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the 2 public subnets."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_app_subnet_cidrs" {
  description = "CIDRs for the 2 private app subnets."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "private_db_subnet_cidrs" {
  description = "CIDRs for the 2 isolated private DB subnets."
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "enable_nat_instance" {
  description = "Enable free-tier t3.micro NAT instance for private app outbound internet."
  type        = bool
  default     = true
}

variable "nat_instance_type" {
  description = "EC2 instance type for the NAT instance (Free Tier eligible)."
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Port the containerized Flask app listens on."
  type        = number
  default     = 5000
}

variable "db_instance_class" {
  description = "RDS instance class (Free Tier eligible)."
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "cloudshop"
}

variable "db_username" {
  description = "Master PostgreSQL username."
  type        = string
  default     = "cloudshop_admin"
}

variable "app_instance_type" {
  description = "EC2 instance type for App servers (Free Tier eligible)."
  type        = string
  default     = "t3.micro"
}

variable "image_tag" {
  description = "Docker image tag in ECR to deploy."
  type        = string
  default     = "latest"
}

variable "asg_min_size" {
  description = "Minimum number of App EC2 instances."
  type        = number
  default     = 1
}

variable "asg_desired_capacity" {
  description = "Desired number of App EC2 instances."
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of App EC2 instances."
  type        = number
  default     = 4
}
