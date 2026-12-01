output "bucket_name" {
  description = "Name of the private S3 media bucket."
  value       = aws_s3_bucket.media.id
}

output "bucket_arn" {
  description = "ARN of the private S3 media bucket."
  value       = aws_s3_bucket.media.arn
}
