variable "name_prefix" {
  description = "Préfixe de nommage des ressources (<projet>-<environnement>)."
  type        = string
}

variable "vpc_id" {
  description = "Identifiant du VPC dans lequel créer les Security Groups."
  type        = string
}

variable "alb_ingress_ports" {
  description = "Ports ouverts sur l'ALB depuis Internet."
  type        = list(number)
  default     = [80, 443]

  validation {
    condition     = alltrue([for p in var.alb_ingress_ports : contains([80, 443], p)])
    error_message = "Seuls les ports 80 (HTTP) et 443 (HTTPS) sont autorisés sur l'ALB."
  }
}

variable "app_port" {
  description = "Port d'écoute de l'application sur les instances."
  type        = number
  default     = 80
}

variable "db_port" {
  description = "Port de la base de données (3306 pour MySQL)."
  type        = number
  default     = 3306
}

variable "instance_profile_name" {
  description = "Profil d'instance IAM existant attaché aux EC2 (LabInstanceProfile dans le Learner Lab)."
  type        = string
  default     = "LabInstanceProfile"
}

variable "tags" {
  description = "Tags supplémentaires appliqués aux ressources."
  type        = map(string)
  default     = {}
}
