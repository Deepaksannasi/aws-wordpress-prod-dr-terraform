output "vpc_id" {
  description = "ID of the WordPress VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Map of public subnet IDs"

  value = {
    for name, subnet in aws_subnet.public :
    name => subnet.id
  }
}

output "private_subnet_ids" {
  description = "Map of private subnet IDs"

  value = {
    for name, subnet in aws_subnet.private :
    name => subnet.id
  }
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}
