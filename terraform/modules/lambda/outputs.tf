output "function_name" {
  description = "Name of the SQS order processor Lambda function."
  value       = aws_lambda_function.order_processor.function_name
}

output "function_arn" {
  description = "ARN of the SQS order processor Lambda function."
  value       = aws_lambda_function.order_processor.arn
}
