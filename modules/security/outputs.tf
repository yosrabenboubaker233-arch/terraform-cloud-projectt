output "alb_security_group_id" {
  description = "Security Group de l'ALB."
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Security Group des instances applicatives."
  value       = aws_security_group.app.id
}

output "db_security_group_id" {
  description = "Security Group de la base de données."
  value       = aws_security_group.db.id
}

output "app_instance_profile_name" {
  description = "Nom du profil d'instance IAM des instances applicatives."
  value       = local.instance_profile_name
}
