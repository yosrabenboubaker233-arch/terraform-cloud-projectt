# Résultats des tests obligatoires

Environnement testé : `dev`  · Date : ____/____/2026  · Testeur : __________

| # | Test | Procédure | Résultat attendu | Résultat obtenu | Capture |
|---|---|---|---|---|---|
| 1 | Format | `terraform fmt -check -recursive` | Aucune différence | ☐ OK | `captures/01-fmt.png` |
| 2 | Validation | `terraform -chdir=environments/dev validate` | Success | ☐ OK | `captures/02-validate.png` |
| 3 | Plan | `terraform -chdir=environments/dev plan` | Plan sans erreur | ☐ OK | `captures/03-plan.png` |
| 4 | Accès Web | Ouvrir `terraform output app_url` | Page disponible | ☐ OK | `captures/04-web.png` |
| 5 | Répartition | `.\scripts\test-load-balancing.ps1 -Environment dev` | Plusieurs hôtes observés | ☐ OK | `captures/05-lb.png` |
| 6 | Panne | `.\scripts\test-failover.ps1 -Environment dev` | Service toujours disponible | ☐ OK (dispo : ___ %) | `captures/06-panne.png` |
| 7 | Auto Scaling | `.\scripts\test-scaling.ps1 -Environment dev -Desired 3` | Nombre d'instances adapté | ☐ OK | `captures/07-scaling.png` |
| 8 | Sécurité DB | `.\scripts\test-db-access.ps1 -Environment dev` | Accès refusé | ☐ OK | `captures/08-db.png` |
| 9 | Destruction | `terraform -chdir=environments/dev destroy` | Ressources supprimées | ☐ OK | `captures/09-destroy.png` |

## Captures demandées (console AWS et GitHub)

- [ ] Pipeline avec fmt, validate et plan réussis (GitHub → Actions)
- [ ] VPC et sous-réseaux (VPC → Your VPCs / Subnets)
- [ ] Load Balancer et Target Group **healthy** (EC2 → Target Groups → Targets)
- [ ] Auto Scaling Group et instances dans 2 AZ
- [ ] RDS dans les sous-réseaux privés, *Publicly accessible : No*
- [ ] Backend distant (S3 → bucket `cloud5-tfstate-…` → `dev/terraform.tfstate`)
- [ ] Page Web accessible (2 hôtes différents)
- [ ] Résultat du test de panne

## Observations

_À compléter : durée de remplacement de l'instance, nombre d'erreurs pendant la panne, etc._
