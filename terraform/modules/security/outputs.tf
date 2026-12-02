output "alb_security_group_id" {
  description = "Security group ID for the Application Load Balancer."
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Security group ID for the App EC2 instances."
  value       = aws_security_group.app.id
}

output "rds_security_group_id" {
  description = "Security group ID for the RDS PostgreSQL instance."
  value       = aws_security_group.rds.id
}

output "app_instance_profile_name" {
  description = "IAM Instance Profile name for App EC2 instances."
  value       = aws_iam_instance_profile.app.name
}

output "app_iam_role_name" {
  description = "IAM Role name for App EC2 instances (useful for Phase 7 IAM testing)."
  value       = aws_iam_role.app.name
}

output "lambda_security_group_id" {
  description = "Security group ID for the Lambda order processor."
  value       = aws_security_group.lambda.id
}

output "lambda_iam_role_arn" {
  description = "IAM Role ARN for the Lambda order processor."
  value       = aws_iam_role.lambda.arn
}
