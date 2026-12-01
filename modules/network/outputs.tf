output "vpc_id" {
  description = "Identifiant du VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "Bloc CIDR du VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Identifiants des sous-réseaux publics."
  value       = [for s in aws_subnet.public : s.id]
}

output "app_subnet_ids" {
  description = "Identifiants des sous-réseaux privés applicatifs."
  value       = [for s in aws_subnet.app : s.id]
}

output "db_subnet_ids" {
  description = "Identifiants des sous-réseaux privés base de données."
  value       = [for s in aws_subnet.db : s.id]
}

output "nat_gateway_ids" {
  description = "Identifiants des NAT Gateways."
  value       = [for n in aws_nat_gateway.this : n.id]
}
