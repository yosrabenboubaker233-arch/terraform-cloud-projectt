output "app_url" {
  description = "URL publique de l'application (Load Balancer)."
  value       = module.load_balancer.url
}

output "vpc_id" {
  description = "Identifiant du VPC."
  value       = module.network.vpc_id
}

output "availability_zones" {
  description = "Zones de disponibilité utilisées."
  value       = local.azs
}

output "autoscaling_group_name" {
  description = "Nom de l'Auto Scaling Group (utile pour les tests de panne et de scaling)."
  value       = module.compute.autoscaling_group_name
}

output "db_endpoint" {
  description = "Point de connexion RDS (privé, joignable uniquement depuis le VPC)."
  value       = module.database.db_endpoint
}

output "db_secret_arn" {
  description = "ARN du secret Secrets Manager des identifiants RDS."
  value       = module.database.master_user_secret_arn
}

output "db_password_parameter" {
  description = "Paramètre SSM du mot de passe RDS (si Secrets Manager n'est pas utilisé)."
  value       = module.database.master_password_parameter
}

output "assets_bucket_name" {
  description = "Nom du bucket S3 du projet."
  value       = module.storage.bucket_name
}
