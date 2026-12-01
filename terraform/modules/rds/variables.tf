variable "project_name" {
  description = "Project prefix for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "private_db_subnet_ids" {
  description = "Two isolated private DB subnet IDs across 2 AZs for the RDS Subnet Group."
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group ID allowing PostgreSQL access only from the App EC2 SG."
  type        = string
}

variable "db_instance_class" {
  description = "RDS instance class (must stay Free Tier eligible)."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = contains(["db.t3.micro", "db.t4g.micro"], var.db_instance_class)
    error_message = "Only Free-Tier eligible db.t3.micro or db.t4g.micro classes are allowed."
  }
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
