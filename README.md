# Terraform Cloud Project : plateforme Web hautement disponible sur AWS avec CI/CD

Projet Terraform 5, parcours Cloud et Réseaux (EPI DigitalSchool).

Ce projet déploie une infrastructure **modulaire, sécurisée et reproductible** avec Terraform. Un **pipeline GitHub Actions** valide le code, produit un plan lisible et contrôle chaque déploiement.

```
Développeurs → GitHub → GitHub Actions → Terraform → AWS (us-east-1)
                                            ├─ Réseau (VPC, 2 AZ, NAT)
                                            ├─ Load Balancer (ALB)
                                            ├─ Auto Scaling (EC2 nginx)
                                            ├─ Base de données (RDS MySQL)
                                            └─ Stockage (S3)
```

Le schéma détaillé est dans [docs/architecture.md](docs/architecture.md).

> **Environnement Cloud : AWS Academy Learner Lab.** Ce compte impose trois contraintes, prises en compte dans le code :
>
> | Contrainte du lab | Adaptation |
> |---|---|
> | Région limitée | `us-east-1` |
> | Création de rôles IAM interdite | Les instances utilisent le profil fourni `LabInstanceProfile` |
> | Fournisseur OIDC interdit | Le pipeline lit les identifiants temporaires du lab dans les **secrets GitHub** (solution de repli prévue au §19.3) |

---

## 1. Arborescence

```
terraform-cloud-project/
├── .github/workflows/terraform.yml   # pipeline CI/CD
├── bootstrap/                        # script de création des buckets S3 (une seule fois)
├── modules/
│   ├── network/        # VPC, subnets, IGW, NAT, routes
│   ├── security/       # Security Groups, profil IAM
│   ├── load-balancer/  # ALB, listeners, target group, health check
│   ├── compute/        # Launch Template, user_data, ASG, scaling
│   ├── database/       # RDS, subnet group, paramètres
│   └── storage/        # S3, versioning, chiffrement, cycle de vie
├── environments/
│   ├── dev/  test/  prod/   # mêmes modules, variables et état distincts
├── scripts/            # tests : répartition, panne, scaling, accès DB
├── docs/               # architecture, sécurité, coûts, tests
├── .gitignore  .gitattributes  .tflint.hcl  README.md  LICENSE
```

Chaque module contient `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` et `README.md`.

---

## 2. Prérequis

### Logiciels (Windows)

```powershell
winget install Git.Git
winget install Hashicorp.Terraform         # version >= 1.10 (verrou S3 natif)
winget install Amazon.AWSCLI
winget install Microsoft.VisualStudioCode
```

### Cloud

- Un accès **AWS Academy Learner Lab** (ou un compte AWS standard, voir la section 9).
- Un dépôt GitHub.

---

## 3. Authentification sans secret dans le code

**Sur le poste.** À chaque session du lab :

1. Dans l'Academy, clique sur **Start Lab** et attends le voyant vert.
2. Ouvre **AWS Details → AWS CLI → Show**.
3. Copie les 3 lignes dans `%USERPROFILE%\.aws\credentials`, sous `[default]`.

Vérifie ensuite la connexion :

```powershell
aws configure set region us-east-1
aws sts get-caller-identity      # l'Arn doit contenir "voclabs"
```

Les identifiants restent **hors du dépôt**.

**Dans le pipeline.** Les mêmes 3 valeurs sont stockées dans *Settings → Secrets and variables → Actions → Secrets* :

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_SESSION_TOKEN`

GitHub les chiffre et les masque dans les journaux. **Il faut les mettre à jour à chaque nouvelle session du lab.**

**Mot de passe RDS.** Il est généré par AWS et stocké dans **Secrets Manager**. Si le lab refuse ce service, il est généré aléatoirement et stocké chiffré dans **SSM Parameter Store** (`db_manage_master_password = false`). Il n'apparaît jamais dans le code.

---

## 4. Mise en place, étape par étape

### Étape 1 : bootstrap (une seule fois)

Le script crée et sécurise le bucket de l'état (`cloud5-tfstate-<compte>`) et les buckets `assets` de dev, test et prod. Voir [bootstrap/README.md](bootstrap/README.md) pour savoir pourquoi c'est un script AWS CLI et pas du Terraform.

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\bootstrap\bootstrap-backend.ps1
```

Le nom du bucket d'état affiché à la fin doit être celui inscrit dans `environments/*/backend.tf` (actuellement `cloud5-tfstate-763196569182`).

### Étape 2 : déployer dev depuis le poste

```powershell
cd environments\dev
terraform init
terraform fmt -check -recursive ..\..
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output app_url
```

Ouvre l'URL affichée et actualise plusieurs fois : l'ID de l'instance change. Compte 3 à 5 minutes pour que les instances deviennent *Healthy*.

Après le premier `init`, commite `environments/*/.terraform.lock.hcl`.

### Étape 3 : détruire

```powershell
terraform destroy
```

> ⚠️ **Détruis l'environnement après chaque démonstration.** La NAT Gateway, l'ALB et RDS consomment le budget du lab, même quand la session est arrêtée.

---

## 5. Pipeline CI/CD

### Configuration GitHub (une seule fois)

1. **Secrets** : *Settings → Secrets and variables → Actions → New repository secret*. Crée les 3 secrets de la section 3.
2. **Environnements** : *Settings → Environments*, crée `dev`, `test` et `prod`.
   - Pour `test` et `prod`, coche **Required reviewers** et ajoute-toi. Dans *Deployment branches*, choisis `main`.
   - Sur un dépôt **privé**, cette option demande GitHub Pro, gratuit avec le *GitHub Student Developer Pack*. Sinon, passe le dépôt en public : il ne contient aucun secret.
3. **Protection de branche** : *Settings → Branches*. Sur `main`, exige une Pull Request et les checks `Qualité (fmt, tflint, checkov)` et `Plan dev`.

### Fonctionnement

| Déclencheur | Ce qui se passe |
|---|---|
| **Pull Request** vers `main` | `fmt -check`, TFLint et Checkov, puis `init`, `validate` et `plan` pour **dev, test et prod**. Le plan est publié dans le résumé du job et en artefact `plan.txt` |
| **Merge sur `main`** | Les mêmes plans, puis un **apply automatique de dev** |
| **Run workflow** (manuel) | Choix de l'environnement et de l'action (plan, apply ou destroy). Le plan est publié, puis l'apply attend l'**approbation manuelle** (test et prod) et applique exactement ce plan |

Les étapes du §19.1 sont toutes couvertes : récupérer le dépôt, installer Terraform, s'authentifier, `fmt -check`, `init`, `validate`, `plan`, publier le plan, puis `apply` après validation manuelle.

---

## 6. Modules

| Module | Rôle | Documentation |
|---|---|---|
| `network` | VPC sur 2 AZ, sous-réseaux publics, App et DB, IGW, NAT, routes (sous-réseaux DB sans Internet) | [README](modules/network/README.md) |
| `security` | SG en chaîne ALB → App → DB, profil IAM des instances | [README](modules/security/README.md) |
| `load-balancer` | ALB, Target Group, health check, HTTP et HTTPS en option | [README](modules/load-balancer/README.md) |
| `compute` | Launch Template AL2023 (IMDSv2, EBS chiffré, nginx), ASG, scaling CPU | [README](modules/compute/README.md) |
| `database` | RDS MySQL privé, chiffré, TLS obligatoire, mot de passe hors du code | [README](modules/database/README.md) |
| `storage` | Bucket S3 privé, chiffré, versionné, avec cycle de vie | [README](modules/storage/README.md) |

---

## 7. Variables et outputs principaux

| Variable | dev | test | prod | Description |
|---|---|---|---|---|
| `aws_region` | us-east-1 | us-east-1 | us-east-1 | Région |
| `environment` | dev | test | prod | Validée : dev, test ou prod |
| `project_name` | cloud5 | cloud5 | cloud5 | Préfixe des noms |
| `vpc_cidr` | 10.20.0.0/16 | 10.30.0.0/16 | 10.40.0.0/16 | Validé (/16) |
| `instance_type` | t3.micro | t3.micro | t3.small | Validé (t3/t4g) |
| `min_size` / `max_size` | 2 / 4 | 2 / 4 | 2 / 6 | Validés (min ≥ 2, max ≥ min) |
| `db_instance_class` | db.t3.micro | db.t3.micro | db.t3.small | Validée |
| `single_nat_gateway` | true | true | false | Une NAT, ou une NAT par AZ |
| `db_multi_az` | false | false | true | Instance RDS de secours |
| `instance_profile_name` | LabInstanceProfile | LabInstanceProfile | LabInstanceProfile | Profil IAM des EC2 |

| Output | Description |
|---|---|
| `app_url` | URL publique de l'ALB |
| `autoscaling_group_name` | Nom de l'ASG (pour les tests) |
| `db_endpoint` | Point de connexion RDS (privé) |
| `db_secret_arn` / `db_password_parameter` | Emplacement du mot de passe RDS |
| `assets_bucket_name` | Bucket S3 du projet |

**Conventions** :

- noms au format `<projet>-<env>-<ressource>` ;
- tags `Project`, `Environment`, `Owner` et `ManagedBy` appliqués via `default_tags` ;
- variables en `snake_case`.

---

## 8. Tests

À lancer depuis la racine du dépôt, dans PowerShell :

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\test-load-balancing.ps1 -Environment dev
.\scripts\test-failover.ps1       -Environment dev
.\scripts\test-scaling.ps1        -Environment dev -Desired 3
.\scripts\test-db-access.ps1      -Environment dev
```

Le tableau des résultats est dans [docs/tests.md](docs/tests.md).

---

## 9. Coûts, limites et compte AWS standard

- Les coûts sont détaillés dans [docs/couts.md](docs/couts.md).
- Les choix de sécurité sont expliqués dans [docs/securite.md](docs/securite.md).
- Sur un compte AWS standard, on remplacerait `LabInstanceProfile` par un rôle IAM dédié au moindre privilège. Les identifiants du pipeline seraient remplacés par un rôle OIDC : il n'y aurait alors plus aucun secret stocké dans GitHub.
- Limites : HTTP seulement sans certificat ACM, pas de WAF, page de démonstration statique.

---

## 10. Dépannage

| Symptôme | Cause probable | Solution |
|---|---|---|
| `ExpiredToken` ou `InvalidClientTokenId` | Session du lab terminée | *Start Lab*, puis recopier les identifiants dans `credentials` **et** dans les secrets GitHub |
| `NoCredentials` | Identifiants absents | Vérifier `[default]` dans `%USERPROFILE%\.aws\credentials` |
| `Error acquiring the state lock` | Un autre `plan` ou `apply` est en cours | Attendre, puis `terraform force-unlock <LOCK_ID>` si le verrou est orphelin |
| `Unsupported argument "use_lockfile"` | Terraform < 1.10 | `winget upgrade Hashicorp.Terraform` |
| `S3 bucket does not exist` à l'`init` ou `couldn't find resource` (storage) | Bootstrap non lancé, ou ID de compte différent | Lancer `bootstrap\bootstrap-backend.ps1` et vérifier `backend.tf` |
| `GetBucketObjectLockConfiguration` AccessDenied | Ressource `aws_s3_bucket` bloquée par le Learner Lab | Les buckets sont créés par le script de bootstrap (déjà fait dans ce code) |
| `AccessDenied` sur `secretsmanager` | Service bloqué par le lab | `db_manage_master_password = false` dans `terraform.tfvars` |
| `AccessDenied` sur `iam:CreateRole` | Ancien code qui crée des rôles | Utiliser `LabInstanceProfile` (déjà fait dans ce code) |
| Target Group **unhealthy** | nginx pas encore installé, ou NAT absente | Attendre 5 minutes, puis vérifier la route vers la NAT et `/var/log/cloud-init-output.log` via SSM |
| `destroy` bloqué en prod | `deletion_protection = true` | Passer à `false`, puis `apply` et ensuite `destroy` |

Pour se connecter à une instance **sans SSH** :

```powershell
aws ssm start-session --target <instance-id>
```

Cette commande demande le plugin Session Manager (`winget install Amazon.SessionManagerPlugin`).

---

## Licence

MIT. Voir [LICENSE](LICENSE).
Démonstration du pipeline CI/CD. 
