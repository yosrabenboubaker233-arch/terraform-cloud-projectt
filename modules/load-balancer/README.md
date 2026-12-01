# Module `load-balancer`

Crée un **Application Load Balancer** public, réparti sur les sous-réseaux publics de plusieurs AZ :

- un **Target Group** HTTP avec un health check sur `/`, qui attend un code 200. Une instance devient Healthy après 2 succès et Unhealthy après 2 échecs ;
- un listener **HTTP:80** qui transmet au Target Group ;
- si `certificate_arn` est renseigné, un listener **HTTPS:443** en TLS 1.2/1.3. Le port 80 redirige alors vers HTTPS (code 301) ;
- l'option `drop_invalid_header_fields`, qui protège contre la contrebande de requêtes HTTP.

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe (≤ 28 caractères) |
| `vpc_id` | string | — | VPC |
| `public_subnet_ids` | list(string) | — | Sous-réseaux publics (≥ 2) |
| `alb_security_group_id` | string | — | SG de l'ALB |
| `app_port` | number | `80` | Port cible |
| `health_check_path` | string | `/` | Chemin du health check |
| `certificate_arn` | string | `""` | Certificat ACM (active HTTPS) |
| `enable_deletion_protection` | bool | `false` | Protection contre la suppression |
| `tags` | map(string) | `{}` | Tags supplémentaires |

## Sorties

`alb_arn`, `alb_dns_name`, `alb_arn_suffix`, `target_group_arn`, `url`

## Exemple

```hcl
module "load_balancer" {
  source                = "../../modules/load-balancer"
  name_prefix           = "cloud5-dev"
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
}
```
