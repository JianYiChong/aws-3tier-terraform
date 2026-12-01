output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the 2 public subnets."
  value       = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "IDs of the 2 private application subnets."
  value       = aws_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  description = "IDs of the 2 isolated private database subnets."
  value       = aws_subnet.private_db[*].id
}

output "nat_instance_id" {
  description = "Instance ID of the free-tier NAT instance (null if disabled)."
  value       = var.enable_nat_instance ? aws_instance.nat[0].id : null
}

output "nat_instance_public_ip" {
  description = "Public IP of the free-tier NAT instance (null if disabled)."
  value       = var.enable_nat_instance ? aws_instance.nat[0].public_ip : null
}
