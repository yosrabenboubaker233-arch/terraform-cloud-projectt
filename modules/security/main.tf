###############################################################################
# Module security : Security Groups (ALB -> App -> DB) et profil IAM des
# instances (LabInstanceProfile dans le Learner Lab).
###############################################################################

# --------------------------------------------------------------------------
# Security Groups (créés vides, les règles sont déclarées à part pour éviter
# les dépendances circulaires entre groupes)
# --------------------------------------------------------------------------
resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-sg-alb"
  description = "ALB : HTTP/HTTPS depuis Internet"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name_prefix}-sg-alb" })
}

resource "aws_security_group" "app" {
  name        = "${var.name_prefix}-sg-app"
  description = "Instances applicatives : trafic Web depuis l'ALB uniquement"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name_prefix}-sg-app" })
}

resource "aws_security_group" "db" {
  name        = "${var.name_prefix}-sg-db"
  description = "RDS : connexions depuis le SG applicatif uniquement"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, { Name = "${var.name_prefix}-sg-db" })
}

# ---- ALB ----------------------------------------------------------------
resource "aws_vpc_security_group_ingress_rule" "alb_web" {
  for_each = toset([for p in var.alb_ingress_ports : tostring(p)])

  security_group_id = aws_security_group.alb.id
  description       = "Web depuis Internet (port ${each.value})"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Vers les instances applicatives"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
}

# ---- App ----------------------------------------------------------------
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "Web depuis le SG de l'ALB uniquement"
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = var.app_port
  to_port                      = var.app_port
}

# Sortie HTTP/HTTPS (via la NAT) : mises à jour des paquets et agent SSM
resource "aws_vpc_security_group_egress_rule" "app_web_out" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.app.id
  description       = "Sortie ${each.value} (paquets, SSM, S3)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = tonumber(each.value)
  to_port           = tonumber(each.value)
}

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  description                  = "Vers la base de données"
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
}

# ---- DB -----------------------------------------------------------------
resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  description                  = "Base de données depuis le SG applicatif uniquement"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = var.db_port
  to_port                      = var.db_port
}
# Pas de règle de sortie pour la DB : aucune connexion sortante n'est nécessaire.

# --------------------------------------------------------------------------
# IAM : profil d'instance des EC2
# --------------------------------------------------------------------------
# Adaptation AWS Academy Learner Lab : la création de rôles IAM est interdite.
# On réutilise le profil fourni par le lab (LabInstanceProfile -> rôle LabRole),
# qui permet notamment l'administration via SSM Session Manager (sans SSH).
# Sur un compte AWS standard, on créerait ici un rôle dédié limité à
# AmazonSSMManagedInstanceCore + lecture du bucket du projet (moindre privilège).
locals {
  instance_profile_name = var.instance_profile_name
}
