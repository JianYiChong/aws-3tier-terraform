variable "project_name" {
  description = "Project prefix for resource names."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "lambda_role_arn" {
  description = "IAM Role ARN for the Lambda order processor."
  type        = string
}

variable "private_app_subnet_ids" {
  description = "Private app subnet IDs where the Lambda ENIs will attach."
  type        = list(string)
}

variable "lambda_security_group_id" {
  description = "Security group ID for the Lambda function."
  type        = string
}

variable "sqs_queue_arn" {
  description = "ARN of the SQS queue triggering the Lambda."
  type        = string
}

variable "ssm_db_prefix" {
  description = "SSM Parameter Store prefix for DB credentials."
  type        = string
}

variable "source_dir" {
  description = "Path to the built Lambda deployment package directory."
  type        = string
}
