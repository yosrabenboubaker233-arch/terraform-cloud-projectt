# Module `database`

Crée une base **RDS MySQL 8.0** :

- placée dans un **DB Subnet Group privé**, sur des sous-réseaux sans route vers Internet ;
- `publicly_accessible = false` : la base n'a aucune adresse publique ;
- accessible **uniquement depuis le Security Group applicatif** ;
- **stockage chiffré** (KMS `aws/rds`) et **TLS obligatoire** (`require_secure_transport = 1`) ;
- **aucun mot de passe dans le code** : avec `manage_master_user_password = true`, AWS génère le mot de passe et le stocke dans **Secrets Manager**, avec rotation automatique ;
- sauvegardes automatiques et `multi_az`, `deletion_protection` et snapshot final réglables par environnement.

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe `<projet>-<env>` |
| `db_subnet_ids` | list(string) | — | Sous-réseaux DB (≥ 2) |
| `db_security_group_id` | string | — | SG de la base |
| `engine_version` | string | `8.0` | Version MySQL |
| `instance_class` | string | `db.t3.micro` | Classe RDS (validée) |
| `allocated_storage` | number | `20` | Go (≥ 20) |
| `max_allocated_storage` | number | `0` | Autoscaling du stockage |
| `db_name` | string | `appdb` | Base initiale |
| `db_username` | string | `dbadmin` | Utilisateur administrateur |
| `db_port` | number | `3306` | Port |
| `manage_master_password` | bool | `true` | Secrets Manager (`true`) ou mot de passe aléatoire dans SSM Parameter Store (`false`) |
| `multi_az` | bool | `false` | Instance de secours dans une seconde AZ |
| `backup_retention_period` | number | `1` | Jours de sauvegarde |
| `deletion_protection` | bool | `false` | Protection contre la suppression |
| `skip_final_snapshot` | bool | `true` | Pas de snapshot final |
| `apply_immediately` | bool | `true` | Application immédiate des modifications |
| `tags` | map(string) | `{}` | Tags supplémentaires |

## Sorties

`db_instance_identifier`, `db_endpoint`, `db_address`, `db_port`, `db_name`, `master_user_secret_arn`, `master_password_parameter`

## Lire le mot de passe (administrateur autorisé uniquement)

```bash
aws secretsmanager get-secret-value --secret-id <master_user_secret_arn> --query SecretString --output text
```

Si Secrets Manager est bloqué (`manage_master_password = false`) :

```bash
aws ssm get-parameter --name /cloud5-dev/db/master-password --with-decryption --query Parameter.Value --output text
```
