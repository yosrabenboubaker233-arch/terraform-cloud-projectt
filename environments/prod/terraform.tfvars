# Valeurs de l'environnement PROD : aucune donnée sensible ici.
# Haute disponibilité, protections activées, validation manuelle obligatoire.

aws_region   = "us-east-1"
project_name = "cloud5"
environment  = "prod"
owner        = "yosra"

instance_profile_name = "LabInstanceProfile" # profil fourni par le Learner Lab

vpc_cidr           = "10.40.0.0/16"
az_count           = 2
single_nat_gateway = false # une NAT par AZ

instance_type    = "t3.small"
min_size         = 2
max_size         = 6
desired_capacity = 2

db_manage_master_password  = true # false si Secrets Manager est refusé par le lab
db_instance_class          = "db.t3.small"
db_multi_az                = true # mettre false si refusé par le Learner Lab
db_backup_retention_period = 7
db_deletion_protection     = true
db_skip_final_snapshot     = false

# certificate_arn       = "arn:aws:acm:us-east-1:<compte>:certificate/<id>" # pour activer HTTPS
alb_deletion_protection = true
s3_force_destroy        = false
