output "vpc_id" {
  value       = aws_vpc.this.id
  description = "The VPC ID"
}

output "vpc_cidr" {
  value       = aws_vpc.this.cidr_block
  description = "The VPC CIDR block"
}

output "public_subnet_ids" {
  value       = aws_subnet.public[*].id
  description = "IDs of the public subnets"
}

output "private_subnet_ids" {
  value       = aws_subnet.private[*].id
  description = "IDs of the private subnets"
}

output "internet_gateway_id" {
  value       = aws_internet_gateway.this.id
  description = "The Internet Gateway ID"
}

output "nat_gateway_id" {
  value       = var.enable_nat_gateway ? aws_nat_gateway.this[0].id : null
  description = "The NAT Gateway ID (null if not enabled)"
}

output "default_security_group_id" {
  value       = aws_default_security_group.this.id
  description = "The (empty) default security group ID"
}
