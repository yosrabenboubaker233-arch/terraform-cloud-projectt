# Module `network`

Crée le réseau de la plateforme :

- un VPC avec la résolution DNS activée ;
- des sous-réseaux **publics** pour l'ALB et la NAT Gateway, sans IP publique automatique ;
- des sous-réseaux **privés App** pour les instances EC2, qui sortent vers Internet par la NAT ;
- des sous-réseaux **privés DB** pour RDS, **sans aucune route vers Internet** ;
- une Internet Gateway, une ou plusieurs NAT Gateways et les tables de routage.

Chaque type de sous-réseau a une instance par AZ (`for_each` sur `azs`).

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe `<projet>-<env>` |
| `vpc_cidr` | string | — | CIDR du VPC (validé) |
| `azs` | list(string) | — | Zones de disponibilité (≥ 2) |
| `public_subnet_cidrs` | list(string) | — | Un CIDR par AZ |
| `app_subnet_cidrs` | list(string) | — | Un CIDR par AZ |
| `db_subnet_cidrs` | list(string) | — | Un CIDR par AZ |
| `single_nat_gateway` | bool | `true` | Une seule NAT (`true`) ou une NAT par AZ (`false`) |
| `tags` | map(string) | `{}` | Tags supplémentaires |

## Sorties

`vpc_id`, `vpc_cidr`, `public_subnet_ids`, `app_subnet_ids`, `db_subnet_ids`, `nat_gateway_ids`

## Exemple

```hcl
module "network" {
  source              = "../../modules/network"
  name_prefix         = "cloud5-dev"
  vpc_cidr            = "10.20.0.0/16"
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.20.1.0/24", "10.20.2.0/24"]
  app_subnet_cidrs    = ["10.20.11.0/24", "10.20.12.0/24"]
  db_subnet_cidrs     = ["10.20.21.0/24", "10.20.22.0/24"]
  single_nat_gateway  = true
}
```

> 💰 Chaque NAT Gateway est facturée à l'heure, plus les données qui la traversent. C'est la ressource réseau la plus chère du projet.
