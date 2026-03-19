########################################
# OUTPUT VALUES
########################################

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.tcl_uk_vpc.id
}

output "public_subnet_ids" {
  description = "Public Subnet IDs"
  value       = aws_subnet.tcl_uk_public_sub[*].id
}

output "private_subnet_ids" {
  description = "Private Subnet IDs"
  value       = aws_subnet.tcl_uk_private_sub[*].id
}