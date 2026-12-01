output "queue_url" {
  description = "URL of the SQS order processing queue."
  value       = aws_sqs_queue.orders.url
}

output "queue_arn" {
  description = "ARN of the SQS order processing queue."
  value       = aws_sqs_queue.orders.arn
}

output "dlq_arn" {
  description = "ARN of the SQS Dead-Letter Queue."
  value       = aws_sqs_queue.orders_dlq.arn
}
