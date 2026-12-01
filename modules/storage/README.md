# Module `storage`

Gère la **sécurité** du bucket S3 de l'environnement (`<projet>-<env>-assets-<compte>`) :

- **blocage total de l'accès public** et ACL désactivées ;
- **chiffrement** SSE-S3 (AES256) ;
- **versioning** ;
- une politique qui **refuse les requêtes non TLS** ;
- un **cycle de vie** : passage en STANDARD_IA, expiration des anciennes versions et nettoyage des envois multipart incomplets.

> **Learner Lab** : le bucket est **créé par `bootstrap/bootstrap-backend.ps1`**, puis lu ici avec `data "aws_s3_bucket"`. La ressource `aws_s3_bucket` appelle une API interdite par le lab (`s3:GetBucketObjectLockConfiguration`).

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe `<projet>-<env>` |
| `bucket_suffix` | string | `assets` | Usage du bucket |
| `versioning_enabled` | bool | `true` | Versioning |
| `transition_to_ia_days` | number | `30` | Jours avant STANDARD_IA (≥ 30) |
| `noncurrent_version_expiration_days` | number | `90` | Rétention des anciennes versions |

## Sorties

`bucket_name`, `bucket_arn`

## Exemple

```hcl
module "storage" {
  source        = "../../modules/storage"
  name_prefix   = "cloud5-dev"
  bucket_suffix = "assets"
}
```
