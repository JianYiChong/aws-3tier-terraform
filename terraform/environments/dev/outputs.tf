output "vpc_id" {
  description = "Dev VPC ID."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Dev public subnet IDs."
  value       = module.vpc.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Dev private application subnet IDs."
  value       = module.vpc.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Dev isolated private database subnet IDs."
  value       = module.vpc.private_db_subnet_ids
}

output "nat_instance_id" {
  description = "Free-tier NAT instance ID."
  value       = module.vpc.nat_instance_id
}

output "media_bucket_name" {
  description = "Private S3 media bucket name."
  value       = module.s3.bucket_name
}

output "sqs_queue_url" {
  description = "SQS order processing queue URL."
  value       = module.sqs.queue_url
}

output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint."
  value       = module.rds.db_endpoint
}

output "app_iam_role_name" {
  description = "IAM Role name attached to App EC2 instances."
  value       = module.security.app_iam_role_name
}

output "ecr_repository_url" {
  description = "Amazon ECR repository URL for pushing the Docker image."
  value       = module.compute.ecr_repository_url
}

output "alb_dns_name" {
  description = "Free ALB DNS name."
  value       = module.compute.alb_dns_name
}

output "app_url" {
  description = "Live HTTP URL for Northstar Goods."
  value       = "http://${module.compute.alb_dns_name}"
}

output "asg_name" {
  description = "Auto Scaling Group name."
  value       = module.compute.asg_name
}

output "cloudtrail_name" {
  description = "AWS CloudTrail audit trail name."
  value       = module.monitoring.cloudtrail_name
}

output "cloudwatch_alarms" {
  description = "CloudWatch alarm names."
  value       = module.monitoring.alarm_names
}

output "lambda_function_name" {
  description = "SQS order processor Lambda function name."
  value       = module.lambda.function_name
}
