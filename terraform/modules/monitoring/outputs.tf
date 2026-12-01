output "cloudtrail_name" {
  description = "Name of the AWS CloudTrail audit trail."
  value       = aws_cloudtrail.main.name
}

output "alarm_names" {
  description = "Names of the CloudWatch alarms."
  value = [
    aws_cloudwatch_metric_alarm.alb_5xx.alarm_name,
    aws_cloudwatch_metric_alarm.unhealthy_hosts.alarm_name,
    aws_cloudwatch_metric_alarm.high_cpu.alarm_name,
  ]
}
