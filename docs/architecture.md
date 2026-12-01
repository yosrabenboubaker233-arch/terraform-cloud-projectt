# Architecture

## Schéma d'ensemble

```mermaid
flowchart TB
    user([Utilisateurs Internet])

    subgraph AWS["AWS — région us-east-1"]
        subgraph VPC["VPC 10.20.0.0/16"]
            igw[Internet Gateway]

            subgraph AZA["Zone A"]
                pubA["Public A 10.20.1.0/24<br/>ALB · NAT GW"]
                appA["Privé App A 10.20.11.0/24<br/>EC2 nginx"]
                dbA["Privé DB A 10.20.21.0/24<br/>RDS primaire"]
            end

            subgraph AZB["Zone B"]
                pubB["Public B 10.20.2.0/24<br/>ALB · (NAT GW prod)"]
                appB["Privé App B 10.20.12.0/24<br/>EC2 nginx"]
                dbB["Privé DB B 10.20.22.0/24<br/>RDS standby (prod)"]
            end

            alb{{Application Load Balancer}}
            asg[[Auto Scaling Group<br/>min 2 · max 4]]
        end
        s3[(S3 assets<br/>privé · chiffré · versionné)]
        sm[(Secrets Manager<br/>mot de passe RDS)]
        state[(S3 backend d'état<br/>chiffré · versionné · verrou)]
    end

    user -- "HTTP/HTTPS" --> igw --> alb
    alb --> appA & appB
    asg -. gère .- appA & appB
    appA & appB -- "3306" --> dbA
    dbA -. réplication .- dbB
    appA & appB -- "sortie via NAT" --> pubA
    appA & appB -. lecture .-> s3
```

## Flux CI/CD

```mermaid
flowchart LR
    dev[Développeurs] -->|branche + PR| git[(GitHub)]
    git --> ci[GitHub Actions]
    ci -->|secrets GitHub| iam[Identifiants du Learner Lab]
    ci --> q[fmt · tflint · checkov]
    q --> p[init · validate · plan]
    p -->|plan.txt| review{Revue / approbation}
    review -->|dev : auto après merge| a[apply]
    review -->|test / prod : approbation manuelle| a
    a --> aws[(AWS)]
    p & a <--> st[(Backend S3)]
```

## Rôle de chaque module

| Module | Ressources |
|---|---|
| `network` | VPC, 2 sous-réseaux publics, 2 sous-réseaux privés App, 2 sous-réseaux privés DB, IGW, NAT, routes |
| `security` | SG ALB, SG App et SG DB (en chaîne), profil d'instance `LabInstanceProfile` |
| `load-balancer` | ALB, Target Group, health check, listeners 80/443 |
| `compute` | Launch Template (AL2023, IMDSv2, EBS chiffré), ASG, politique de scaling CPU |
| `database` | RDS MySQL, DB Subnet Group, Parameter Group (TLS obligatoire) |
| `storage` | Bucket S3 privé, versioning, chiffrement, cycle de vie |

## Plan d'adressage

Les CIDR des sous-réseaux sont calculés automatiquement à partir de `vpc_cidr` avec `cidrsubnet(vpc_cidr, 8, n)` :

| Environnement | VPC | Publics | App | DB |
|---|---|---|---|---|
| dev | 10.20.0.0/16 | 10.20.1-2.0/24 | 10.20.11-12.0/24 | 10.20.21-22.0/24 |
| test | 10.30.0.0/16 | 10.30.1-2.0/24 | 10.30.11-12.0/24 | 10.30.21-22.0/24 |
| prod | 10.40.0.0/16 | 10.40.1-2.0/24 | 10.40.11-12.0/24 | 10.40.21-22.0/24 |

Chaque environnement a son propre VPC, sans chevauchement d'adresses. Un peering reste donc possible plus tard.

## Différences entre environnements

| Paramètre | dev | test | prod |
|---|---|---|---|
| NAT Gateway | 1 | 1 | 1 par AZ |
| EC2 | t3.micro, 2 à 4 | t3.micro, 2 à 4 | t3.small, 2 à 6 |
| RDS | db.t3.micro, mono-AZ | db.t3.micro, mono-AZ | db.t3.small, **Multi-AZ** |
| Sauvegardes RDS | 1 jour | 1 jour | 7 jours + snapshot final |
| Protection contre la suppression | non | non | ALB et RDS |
| Déploiement | automatique après merge | manuel + approbation | manuel + approbation |
