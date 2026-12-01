variable "name_prefix" {
  description = "Préfixe de nommage des ressources (<projet>-<environnement>)."
  type        = string
}

variable "db_subnet_ids" {
  description = "Sous-réseaux privés de la base (au moins 2 AZ)."
  type        = list(string)

  validation {
    condition     = length(var.db_subnet_ids) >= 2
    error_message = "Un DB Subnet Group RDS nécessite au moins deux AZ."
  }
}

variable "db_security_group_id" {
  description = "Security Group de la base de données."
  type        = string
}

variable "engine_version" {
  description = "Version de MySQL (version majeure ou majeure.mineure)."
  type        = string
  default     = "8.0"
}

variable "instance_class" {
  description = "Classe d'instance RDS."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = can(regex("^db\\.t[34][g]?\\.(micro|small|medium)$", var.instance_class))
    error_message = "Pour maîtriser les coûts, seules les classes db.t3/db.t4g de micro à medium sont autorisées."
  }
}

variable "allocated_storage" {
  description = "Stockage initial en Go."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20
    error_message = "RDS MySQL impose au moins 20 Go."
  }
}

variable "max_allocated_storage" {
  description = "Stockage maximal en Go pour l'autoscaling du stockage (0 = désactivé)."
  type        = number
  default     = 0
}

variable "db_name" {
  description = "Nom de la base de données initiale."
  type        = string
  default     = "appdb"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,63}$", var.db_name))
    error_message = "db_name doit commencer par une lettre et ne contenir que des lettres, chiffres ou _."
  }
}

variable "db_username" {
  description = "Nom de l'utilisateur administrateur (le mot de passe est géré par Secrets Manager)."
  type        = string
  default     = "dbadmin"

  validation {
    condition     = !contains(["admin", "root", "mysql"], lower(var.db_username))
    error_message = "Évitez les noms d'administrateur prévisibles (admin, root, mysql)."
  }
}

variable "db_port" {
  description = "Port de la base de données."
  type        = number
  default     = 3306
}

variable "manage_master_password" {
  description = "true = mot de passe géré par Secrets Manager ; false = mot de passe aléatoire stocké dans SSM Parameter Store."
  type        = bool
  default     = true
}

variable "multi_az" {
  description = "Déploie une instance de secours dans une seconde AZ (recommandé en prod, coût doublé)."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Nombre de jours de conservation des sauvegardes automatiques (0 à 35)."
  type        = number
  default     = 1

  validation {
    condition     = var.backup_retention_period >= 0 && var.backup_retention_period <= 35
    error_message = "backup_retention_period doit être compris entre 0 et 35."
  }
}

variable "deletion_protection" {
  description = "Empêche la suppression de la base (true en prod)."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Ne pas créer de snapshot final lors de la suppression (true en dev/test)."
  type        = bool
  default     = true
}

variable "apply_immediately" {
  description = "Applique les modifications immédiatement plutôt qu'à la fenêtre de maintenance."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags supplémentaires appliqués aux ressources."
  type        = map(string)
  default     = {}
}
