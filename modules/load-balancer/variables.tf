variable "name_prefix" {
  description = "Préfixe de nommage des ressources (<projet>-<environnement>)."
  type        = string

  validation {
    condition     = length(var.name_prefix) <= 28
    error_message = "name_prefix doit faire 28 caractères au maximum (limite de 32 caractères pour les noms d'ALB et de Target Group)."
  }
}

variable "vpc_id" {
  description = "Identifiant du VPC."
  type        = string
}

variable "public_subnet_ids" {
  description = "Sous-réseaux publics de l'ALB (au moins 2 AZ)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Un ALB nécessite des sous-réseaux dans au moins deux AZ."
  }
}

variable "alb_security_group_id" {
  description = "Security Group de l'ALB."
  type        = string
}

variable "app_port" {
  description = "Port des instances ciblées."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Chemin HTTP utilisé par le health check."
  type        = string
  default     = "/"
}

variable "certificate_arn" {
  description = "ARN d'un certificat ACM pour activer HTTPS (vide = HTTP seulement)."
  type        = string
  default     = ""
}

variable "enable_deletion_protection" {
  description = "Protection contre la suppression de l'ALB (recommandé en prod)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags supplémentaires appliqués aux ressources."
  type        = map(string)
  default     = {}
}
