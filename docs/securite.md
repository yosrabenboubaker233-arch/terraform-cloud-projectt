# Choix de sécurité

| Exigence du cahier des charges | Mise en œuvre |
|---|---|
| ALB : HTTP/HTTPS depuis Internet | `sg-alb` n'ouvre que 80 et 443 (variable validée). HTTPS en TLS 1.2/1.3 si un certificat ACM est fourni. `drop_invalid_header_fields` activé |
| Instances : trafic Web depuis le SG de l'ALB uniquement | Règle d'entrée `sg-app` avec `referenced_security_group_id = sg-alb`. Instances sans IP publique, dans les sous-réseaux privés |
| Base : connexions depuis le SG applicatif uniquement | Règle d'entrée `sg-db` qui référence `sg-app`. Sous-réseaux DB **sans route Internet**. `publicly_accessible = false` |
| Aucun secret dans Git | Mot de passe RDS généré par AWS (**Secrets Manager**), ou aléatoire et chiffré dans **SSM Parameter Store** en solution de repli. Identifiants du pipeline dans les **secrets GitHub**, chiffrés et masqués dans les journaux. `.gitignore` sur tfstate, plans et `*.secret.tfvars` |
| Accès administratif limité et justifié | **Pas de SSH, pas de port 22.** Accès par **SSM Session Manager**, authentifié par IAM et journalisé dans CloudTrail |
| Buckets S3 non publics | Les 4 blocages d'accès public, ACL désactivées et politique qui refuse les requêtes non TLS |
| Chiffrement des données et de l'état | État : SSE-S3 + `encrypt = true` + versioning. RDS : stockage chiffré KMS + TLS obligatoire. EBS : chiffré. S3 assets : SSE-S3 |
| IAM au moindre privilège | Le Learner Lab interdit de créer des rôles IAM : les instances utilisent le profil imposé `LabInstanceProfile`. Sur un compte standard : rôle dédié limité à SSM et à la lecture du bucket du projet, et rôles OIDC séparés `plan` (lecture seule) et `apply` pour le pipeline |

## Mesures complémentaires

- **IMDSv2 obligatoire** sur les instances : protège contre le vol d'identifiants par SSRF.
- **Verrouillage de l'état** (`use_lockfile`) : empêche deux `apply` simultanés.
- **Séparation des états** dev, test et prod (une clé S3 par environnement).
- **Protection de la prod** : `deletion_protection` sur RDS et l'ALB, snapshot final de la base, approbation manuelle et branche `main` protégée.
- **Analyse statique** (Checkov) et **lint** (TFLint) à chaque Pull Request.
- **Secrets du pipeline** : identifiants **temporaires** (quelques heures), stockés dans le coffre GitHub, jamais affichés dans les journaux.

## Limites connues

- **Contraintes du Learner Lab** : pas de rôle IAM dédié (le `LabRole` a plus de droits que nécessaire) et pas d'OIDC (identifiants stockés dans GitHub, à renouveler à chaque session). Ce sont des écarts imposés par l'environnement, documentés ici. Le code est prêt à être adapté à un compte standard.
- Sans certificat ACM ni nom de domaine, l'application est servie en HTTP seulement.
- Il n'y a pas de WAF devant l'ALB. AWS WAF serait une évolution possible, mais elle est payante.
