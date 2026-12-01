output "db_endpoint" {
  description = "RDS PostgreSQL endpoint (host:port)."
  value       = aws_db_instance.postgres.endpoint
}

output "db_address" {
  description = "RDS PostgreSQL hostname."
  value       = aws_db_instance.postgres.address
}

output "ssm_parameter_prefix" {
  description = "SSM Parameter Store prefix for DB credentials."
  value       = local.ssm_prefix
}
