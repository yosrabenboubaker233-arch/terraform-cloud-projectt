variable "name_prefix" {
  description = "Préfixe de nommage des ressources (<projet>-<environnement>)."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloc CIDR du VPC, par exemple 10.20.0.0/16."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr doit être un bloc CIDR IPv4 valide."
  }
}

variable "azs" {
  description = "Liste des zones de disponibilité utilisées (au moins 2)."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2
    error_message = "Au moins deux zones de disponibilité sont requises."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR des sous-réseaux publics (un par AZ, même ordre que azs)."
  type        = list(string)
}

variable "app_subnet_cidrs" {
  description = "CIDR des sous-réseaux privés applicatifs (un par AZ)."
  type        = list(string)
}

variable "db_subnet_cidrs" {
  description = "CIDR des sous-réseaux privés base de données (un par AZ)."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "true = une seule NAT Gateway (moins cher) ; false = une NAT par AZ (haute disponibilité)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags supplémentaires appliqués aux ressources."
  type        = map(string)
  default     = {}
}
