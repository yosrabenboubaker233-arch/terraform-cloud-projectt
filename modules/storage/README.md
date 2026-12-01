# Module `storage`

Crée un bucket S3 **privé** pour les ressources, les journaux ou les sauvegardes :

- **blocage total de l'accès public** (les 4 options) et ACL désactivées (`BucketOwnerEnforced`) ;
- **chiffrement** SSE-S3 (AES256) par défaut ;
- **versioning** activé ;
- une politique de bucket qui **refuse les requêtes non TLS** ;
- un **cycle de vie** : passage en STANDARD_IA, expiration des anciennes versions et nettoyage des envois multipart incomplets.

Le nom du bucket est `<projet>-<env>-<suffixe>-<id_compte>`, ce qui le rend unique au niveau mondial.

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | string | — | Préfixe `<projet>-<env>` |
| `bucket_suffix` | string | `assets` | Usage du bucket |
| `versioning_enabled` | bool | `true` | Versioning |
| `force_destroy` | bool | `false` | Vider le bucket au `destroy` |
| `transition_to_ia_days` | number | `30` | Jours avant STANDARD_IA (≥ 30) |
| `noncurrent_version_expiration_days` | number | `90` | Rétention des anciennes versions |
| `tags` | map(string) | `{}` | Tags supplémentaires |

## Sorties

`bucket_name`, `bucket_arn`

## Exemple

```hcl
module "storage" {
  source        = "../../modules/storage"
  name_prefix   = "cloud5-dev"
  force_destroy = true
}
```
