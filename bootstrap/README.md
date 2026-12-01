# Bootstrap

Crée et sécurise, **avant Terraform**, les buckets S3 dont le projet a besoin :

| Bucket | Rôle |
|---|---|
| `cloud5-tfstate-<compte>` | Backend distant de l'état Terraform (une clé par environnement) |
| `cloud5-<env>-assets-<compte>` | Bucket de ressources de chaque environnement (dev, test et prod) |

Chaque bucket est sécurisé ainsi : accès public bloqué, ACL désactivées, versioning, chiffrement SSE-S3, requêtes HTTP refusées, expiration des anciennes versions et tags obligatoires.

## Utilisation (une seule fois, depuis la racine du projet)

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\bootstrap\bootstrap-backend.ps1
```

Le script est idempotent : on peut le relancer sans risque.

## Pourquoi un script plutôt que Terraform ?

Dans l'AWS Academy Learner Lab, une politique d'organisation (SCP) interdit `s3:GetBucketObjectLockConfiguration`. La ressource Terraform `aws_s3_bucket` appelle cette API après chaque création : elle échoue donc toujours.

- Le **bucket d'état** doit de toute façon exister avant `terraform init` (§16.2 du cahier des charges).
- Les **buckets assets** sont ensuite lus par Terraform (`data "aws_s3_bucket"`). Le module `storage` gère leur sécurité : versioning, chiffrement, blocage public, TLS et cycle de vie.

Sur un compte AWS standard, ces buckets seraient créés directement par Terraform.
