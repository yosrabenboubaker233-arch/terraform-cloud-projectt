# Module `security`

Crée une chaîne de filtrage en trois niveaux et fournit le profil IAM des instances.

```
Internet ──80/443──▶ [SG ALB] ──80──▶ [SG App] ──3306──▶ [SG DB]
```

| SG | Entrée | Sortie |
|---|---|---|
| `sg-alb` | 80 et 443 depuis `0.0.0.0/0` | port applicatif vers `sg-app` uniquement |
| `sg-app` | port applicatif depuis `sg-alb` uniquement | 80/443 (via la NAT), 3306 vers `sg-db` |
| `sg-db` | 3306 depuis `sg-app` uniquement | aucune |

**Accès administratif** : il n'y a pas de SSH et aucun port 22 n'est ouvert. L'administration passe par **SSM Session Manager**, grâce à la politique `AmazonSSMManagedInstanceCore`. Chaque session est authentifiée par IAM et journalisée.

**Profil IAM des instances** : le Learner Lab interdit de créer des rôles IAM. Le module réutilise donc le profil fourni `LabInstanceProfile` (rôle `LabRole`). Sur un compte AWS standard, on créerait un rôle dédié limité à SSM et à la lecture du bucket du projet.

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe `<projet>-<env>` |
| `vpc_id` | string | — | VPC cible |
| `alb_ingress_ports` | list(number) | `[80, 443]` | Ports ouverts sur l'ALB (validés) |
| `app_port` | number | `80` | Port applicatif |
| `db_port` | number | `3306` | Port de la base |
| `instance_profile_name` | string | `LabInstanceProfile` | Profil IAM existant des instances |
| `tags` | map(string) | `{}` | Tags supplémentaires |

## Sorties

`alb_security_group_id`, `app_security_group_id`, `db_security_group_id`, `app_instance_profile_name`

## Exemple

```hcl
module "security" {
  source            = "../../modules/security"
  name_prefix       = "cloud5-dev"
  vpc_id            = module.network.vpc_id
}
```
