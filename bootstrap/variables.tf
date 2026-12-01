variable "aws_region" {
  description = "Région du bucket d'état (us-east-1 pour le Learner Lab)."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Préfixe de nommage (doit être identique à celui des environnements)."
  type        = string
  default     = "cloud5"
}

variable "owner" {
  description = "Propriétaire des ressources (tag Owner)."
  type        = string
  default     = "yosra"
}
