# Valeurs de l'environnement TEST : aucune donnée sensible ici.
# Proche de la prod mais réduit, déploiement après revue (approbation manuelle).

aws_region   = "us-east-1"
project_name = "cloud5"
environment  = "test"
owner        = "yosra"

instance_profile_name = "LabInstanceProfile" # profil fourni par le Learner Lab

vpc_cidr           = "10.30.0.0/16"
az_count           = 2
single_nat_gateway = true

instance_type    = "t3.micro"
min_size         = 2
max_size         = 4
desired_capacity = 2

db_manage_master_password  = true # false si Secrets Manager est refusé par le lab
db_instance_class          = "db.t3.micro"
db_multi_az                = false
db_backup_retention_period = 1
db_deletion_protection     = false
db_skip_final_snapshot     = true

alb_deletion_protection = false
s3_force_destroy        = true
