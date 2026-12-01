variable "name_prefix" {
  description = "Préfixe de nommage des ressources (<projet>-<environnement>)."
  type        = string
}

variable "bucket_suffix" {
  description = "Suffixe décrivant l'usage du bucket (ex. assets, logs, backups)."
  type        = string
  default     = "assets"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.bucket_suffix))
    error_message = "bucket_suffix : 3 à 20 caractères, minuscules, chiffres et tirets uniquement."
  }
}

variable "versioning_enabled" {
  description = "Active le versioning des objets."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Autorise terraform destroy même si le bucket contient des objets (true en dev/test)."
  type        = bool
  default     = false
}

variable "transition_to_ia_days" {
  description = "Nombre de jours avant le passage des objets en STANDARD_IA (minimum 30)."
  type        = number
  default     = 30

  validation {
    condition     = var.transition_to_ia_days >= 30
    error_message = "AWS impose au moins 30 jours avant une transition vers STANDARD_IA."
  }
}

variable "noncurrent_version_expiration_days" {
  description = "Nombre de jours de conservation des anciennes versions d'objets."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Tags supplémentaires appliqués aux ressources."
  type        = map(string)
  default     = {}
}
