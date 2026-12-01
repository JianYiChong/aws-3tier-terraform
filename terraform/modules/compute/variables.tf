variable "project_name" {
  description = "Project prefix for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the Application Load Balancer."
  type        = list(string)
}

variable "private_app_subnet_ids" {
  description = "Private app subnet IDs for the EC2 Auto Scaling Group."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID for the ALB."
  type        = string
}

variable "app_security_group_id" {
  description = "Security group ID for the App EC2 instances."
  type        = string
}

variable "app_instance_profile_name" {
  description = "IAM Instance Profile name for App EC2 instances."
  type        = string
}

variable "app_port" {
  description = "Container port exposed by the Flask application."
  type        = number
  default     = 5000
}

variable "app_instance_type" {
  description = "EC2 instance type for App servers (must stay Free Tier eligible)."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.app_instance_type)
    error_message = "Only Free-Tier eligible t2.micro or t3.micro instance types are allowed."
  }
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

variable "ssm_db_prefix" {
  description = "SSM Parameter Store prefix for DB connection details."
  type        = string
}

variable "s3_bucket_name" {
  description = "S3 media bucket name."
  type        = string
}

variable "sqs_queue_url" {
  description = "SQS order queue URL."
  type        = string
}
