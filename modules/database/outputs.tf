output "db_instance_identifier" {
  description = "Identifiant de l'instance RDS."
  value       = aws_db_instance.this.identifier
}

output "db_endpoint" {
  description = "Point de connexion de la base (host:port), joignable uniquement depuis le VPC."
  value       = aws_db_instance.this.endpoint
}

output "db_address" {
  description = "Nom d'hôte de la base."
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Port de la base."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nom de la base initiale."
  value       = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "ARN du secret Secrets Manager des identifiants (si manage_master_password = true)."
  value       = try(aws_db_instance.this.master_user_secret[0].secret_arn, null)
}

output "master_password_parameter" {
  description = "Paramètre SSM du mot de passe (si manage_master_password = false)."
  value       = try(aws_ssm_parameter.db_password[0].name, null)
}
