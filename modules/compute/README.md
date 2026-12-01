# Module `compute`

Crée la couche applicative :

- un **Launch Template** :
  - Amazon Linux 2023, dernière AMI lue dans le paramètre public SSM ;
  - `user_data` qui installe nginx et affiche le nom d'hôte, l'ID de l'instance et l'AZ ;
  - **IMDSv2 obligatoire** et volume racine gp3 **chiffré** ;
- un **Auto Scaling Group** dans les sous-réseaux **privés** de plusieurs AZ, enregistré dans le Target Group de l'ALB. Il utilise le health check de type `ELB` ;
- un **Instance Refresh** progressif à chaque modification du Launch Template ;
- une **politique de scaling** (Target Tracking) qui vise un CPU moyen de 50 %.

Les instances n'ont **aucune IP publique**. On les administre via SSM Session Manager.

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe `<projet>-<env>` |
| `project_name` | string | — | Nom du projet (page Web) |
| `environment` | string | — | Environnement (page Web) |
| `app_subnet_ids` | list(string) | — | Sous-réseaux privés (≥ 2) |
| `app_security_group_id` | string | — | SG applicatif |
| `instance_profile_name` | string | — | Profil IAM |
| `target_group_arn` | string | — | Target Group de l'ALB |
| `ami_id` | string | `""` | AMI forcée (vide = AL2023) |
| `instance_type` | string | `t3.micro` | Type d'instance (validé) |
| `min_size` / `max_size` / `desired_capacity` | number | `2` / `4` / `2` | Capacités de l'ASG |
| `cpu_target_value` | number | `50` | CPU cible (%) |
| `root_volume_size` | number | `8` | Taille du disque (Go) |
| `detailed_monitoring` | bool | `false` | Surveillance détaillée |
| `tags` | map(string) | `{}` | Tags supplémentaires |

## Sorties

`autoscaling_group_name`, `launch_template_id`, `ami_id`

## Exemple

```hcl
module "compute" {
  source                = "../../modules/compute"
  name_prefix           = "cloud5-dev"
  project_name          = "cloud5"
  environment           = "dev"
  app_subnet_ids        = module.network.app_subnet_ids
  app_security_group_id = module.security.app_security_group_id
  instance_profile_name = module.security.app_instance_profile_name
  target_group_arn      = module.load_balancer.target_group_arn
}
```
