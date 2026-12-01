output "ecr_repository_url" {
  description = "Amazon ECR repository URL for pushing the Docker image."
  value       = aws_ecr_repository.app.repository_url
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.app.dns_name
}

output "alb_arn_suffix" {
  description = "ARN suffix of the ALB for CloudWatch metrics."
  value       = aws_lb.app.arn_suffix
}

output "target_group_arn_suffix" {
  description = "ARN suffix of the Target Group for CloudWatch metrics."
  value       = aws_lb_target_group.app.arn_suffix
}

output "asg_name" {
  description = "Name of the Auto Scaling Group."
  value       = aws_autoscaling_group.app.name
}
