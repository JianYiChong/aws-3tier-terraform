variable "project_name" {
  description = "Project prefix for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created."
  type        = string
}

variable "app_port" {
  description = "Port the containerized Flask application listens on."
  type        = number
  default     = 5000
}

variable "media_bucket_arn" {
  description = "ARN of the S3 media bucket for scoped IAM permissions."
  type        = string
}

variable "sqs_queue_arn" {
  description = "ARN of the SQS order queue for scoped IAM permissions."
  type        = string
}
