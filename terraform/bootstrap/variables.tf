variable "aws_region" {
  description = "AWS region where the Terraform state bucket and DynamoDB lock table will live."
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Project prefix used for naming remote state resources."
  type        = string
  default     = "northstar"
}

variable "environment" {
  description = "Deployment environment tag."
  type        = string
  default     = "dev"
}
