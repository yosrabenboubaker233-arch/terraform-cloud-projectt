# ---------------------------------------------------------------------------
# Variables générales
# ---------------------------------------------------------------------------
variable "aws_region" {
  description = "Région de déploiement."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Préfixe de nommage des ressources."
  type        = string
  default     = "cloud5"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,15}$", var.project_name))
    error_message = "project_name : 3 à 16 caractères, minuscules, chiffres et tirets, commençant par une lettre."
  }
}

variable "environment" {
  description = "Nom de l'environnement."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "owner" {
  description = "Propriétaire des ressources (tag Owner)."
  type        = string
}

# ---------------------------------------------------------------------------
# Réseau
# ---------------------------------------------------------------------------
variable "vpc_cidr" {
  description = "Bloc réseau principal (un /16 est attendu)."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && endswith(var.vpc_cidr, "/16")
    error_message = "vpc_cidr doit être un bloc CIDR IPv4 valide en /16."
  }
}

variable "az_count" {
  description = "Nombre de zones de disponibilité utilisées."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count doit valoir 2 ou 3."
  }
}

variable "single_nat_gateway" {
  description = "Une seule NAT Gateway (true, économique) ou une par AZ (false, haute disponibilité)."
  type        = bool
  default     = true
}

variable "instance_profile_name" {
  description = "Profil IAM existant des instances (LabInstanceProfile dans le Learner Lab)."
  type        = string
  default     = "LabInstanceProfile"
}

# ---------------------------------------------------------------------------
# Load Balancer
# ---------------------------------------------------------------------------
variable "certificate_arn" {
  description = "Certificat ACM pour HTTPS (vide = HTTP seulement)."
  type        = string
  default     = ""
}

variable "alb_deletion_protection" {
  description = "Protection contre la suppression de l'ALB."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Compute
# ---------------------------------------------------------------------------
variable "instance_type" {
  description = "Type d'instance EC2."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 2
    error_message = "Au moins 2 instances sont requises (une par AZ) pour la haute disponibilité."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size doit être supérieur ou égal à min_size."
  }
}

variable "desired_capacity" {
  description = "Nombre d'instances souhaité."
  type        = number
  default     = 2
}

# ---------------------------------------------------------------------------
# Base de données
# ---------------------------------------------------------------------------
variable "db_instance_class" {
  description = "Classe RDS."
  type        = string
  default     = "db.t3.micro"
}

variable "db_manage_master_password" {
  description = "Mot de passe RDS géré par Secrets Manager (true) ou par SSM Parameter Store (false)."
  type        = bool
  default     = true
}

variable "db_multi_az" {
  description = "Instance RDS de secours dans une seconde AZ."
  type        = bool
  default     = false
}

variable "db_backup_retention_period" {
  description = "Jours de conservation des sauvegardes RDS."
  type        = number
  default     = 1
}

variable "db_deletion_protection" {
  description = "Protection contre la suppression de la base."
  type        = bool
  default     = false
}

variable "db_skip_final_snapshot" {
  description = "Ne pas créer de snapshot final à la suppression."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# Stockage
# ---------------------------------------------------------------------------
variable "s3_force_destroy" {
  description = "Autorise la suppression du bucket même s'il contient des objets."
  type        = bool
  default     = true
}
