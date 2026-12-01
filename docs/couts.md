# Estimation des coûts

> Ces chiffres sont des **ordres de grandeur** pour la région us-east-1 (Virginie du Nord), à la demande, hors offre gratuite. **Vérifiez-les** avec l'[AWS Pricing Calculator](https://calculator.aws/) ou **Infracost** (`infracost breakdown --path environments/dev`) avant la soutenance : les tarifs évoluent.

## Ressources payantes identifiées

| Ressource | Facturation | Ordre de grandeur (dev) |
|---|---|---|
| **NAT Gateway** ×1 | à l'heure + par Go traité | ≈ 1,2 $/jour |
| **Application Load Balancer** | à l'heure + LCU | ≈ 0,7 $/jour |
| **EC2** t3.micro ×2 | à l'heure | ≈ 0,6 $/jour |
| **RDS** db.t3.micro mono-AZ + 20 Go gp3 | à l'heure + stockage | ≈ 0,5 $/jour |
| **IPv4 publiques** (ALB ×2, NAT ×1) | ≈ 0,005 $/h par IP | ≈ 0,4 $/jour |
| Volumes EBS 8 Go ×2 | par Go-mois | < 0,1 $/jour |
| Secrets Manager (secret RDS) | par secret-mois | < 0,02 $/jour |
| S3 (assets + état) | par Go + requêtes | quelques centimes |
| **Total dev** | | **≈ 3,5 $/jour, soit ≈ 100 $/mois s'il n'est jamais détruit** |

La prod coûte environ **2,5 à 3 fois plus** : 2 NAT, RDS Multi-AZ en db.t3.small et EC2 en t3.small.

## Règles appliquées pour maîtriser les coûts

1. **Détruire l'environnement de test dès la fin de la démonstration** :
   ```powershell
   terraform -chdir=environments/test destroy
   ```
   On peut aussi lancer le pipeline : *Run workflow* → `test` → `destroy`.
2. Une seule NAT Gateway en dev et en test (`single_nat_gateway = true`).
3. Types d'instance limités par une validation : `t3/t4g` jusqu'à `medium` pour EC2, `db.t3/db.t4g` jusqu'à `medium` pour RDS.
4. `max_size` de l'ASG plafonné à 10.
5. Surveillance CloudWatch détaillée désactivée par défaut.
6. Cycle de vie S3 : passage en STANDARD_IA et expiration des anciennes versions.
7. **Surveiller le crédit restant du Learner Lab**, affiché sur la page du lab (budget limité, par exemple 50 $ ou 100 $).

## Vérifier qu'il ne reste rien après `destroy`

```powershell
aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=cloud5 Key=Environment,Values=test --query "ResourceTagMappingList[].ResourceARN"
aws ec2 describe-nat-gateways --filter Name=state,Values=available --query "NatGateways[].NatGatewayId"
aws ec2 describe-addresses --query "Addresses[].PublicIp"
```
