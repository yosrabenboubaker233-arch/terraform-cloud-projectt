variable "name_prefix" {
  description = "Préfixe de nommage des ressources (<projet>-<environnement>)."
  type        = string
}

variable "project_name" {
  description = "Nom du projet (affiché sur la page de démonstration)."
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement (affiché sur la page de démonstration)."
  type        = string
}

variable "app_subnet_ids" {
  description = "Sous-réseaux privés applicatifs de l'Auto Scaling Group (au moins 2 AZ)."
  type        = list(string)

  validation {
    condition     = length(var.app_subnet_ids) >= 2
    error_message = "L'Auto Scaling Group doit couvrir au moins deux AZ."
  }
}

variable "app_security_group_id" {
  description = "Security Group des instances applicatives."
  type        = string
}

variable "instance_profile_name" {
  description = "Profil d'instance IAM attaché aux instances."
  type        = string
}

variable "target_group_arn" {
  description = "Target Group de l'ALB dans lequel enregistrer les instances."
  type        = string
}

variable "ami_id" {
  description = "AMI à utiliser (vide = dernière Amazon Linux 2023)."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "Type d'instance EC2."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^t[34][ag]?\\.(nano|micro|small|medium)$", var.instance_type))
    error_message = "Pour maîtriser les coûts, seuls les types t3/t3a/t4g de nano à medium sont autorisés."
  }
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 1
    error_message = "min_size doit être au moins égal à 1."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size <= 10
    error_message = "max_size est limité à 10 pour maîtriser les coûts."
  }
}

variable "desired_capacity" {
  description = "Nombre d'instances souhaité au déploiement."
  type        = number
  default     = 2
}

variable "cpu_target_value" {
  description = "CPU moyen cible (%) de la politique de scaling."
  type        = number
  default     = 50

  validation {
    condition     = var.cpu_target_value > 10 && var.cpu_target_value < 90
    error_message = "cpu_target_value doit être compris entre 10 et 90."
  }
}

variable "root_volume_size" {
  description = "Taille du volume racine en Go."
  type        = number
  default     = 8
}

variable "detailed_monitoring" {
  description = "Active la surveillance CloudWatch détaillée (1 min, payante)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags supplémentaires appliqués aux ressources."
  type        = map(string)
  default     = {}
}
