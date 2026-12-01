###############################################################################
# Module database : RDS MySQL dans un groupe de sous-réseaux privés,
# chiffré, non public, mot de passe géré par AWS Secrets Manager.
###############################################################################

# Mot de passe de secours, utilisé seulement si Secrets Manager n'est pas
# disponible (manage_master_password = false) : généré aléatoirement et stocké
# chiffré dans SSM Parameter Store. Il n'apparaît jamais dans le code ni dans Git.
resource "random_password" "db" {
  count = var.manage_master_password ? 0 : 1

  length           = 24
  special          = true
  override_special = "!#%^*()-_=+"
}

resource "aws_ssm_parameter" "db_password" {
  count = var.manage_master_password ? 0 : 1

  name        = "/${var.name_prefix}/db/master-password"
  description = "Mot de passe administrateur RDS ${var.name_prefix}"
  type        = "SecureString"
  value       = random_password.db[0].result

  tags = var.tags
}

resource "aws_db_subnet_group" "this" {
  name        = "${var.name_prefix}-db-subnets"
  description = "Sous-réseaux privés de la base ${var.name_prefix}"
  subnet_ids  = var.db_subnet_ids

  tags = merge(var.tags, { Name = "${var.name_prefix}-db-subnets" })
}

resource "aws_db_parameter_group" "this" {
  name        = "${var.name_prefix}-mysql8"
  family      = "mysql8.0"
  description = "Paramètres MySQL ${var.name_prefix}"

  # Forcer les connexions chiffrées (TLS)
  parameter {
    name  = "require_secure_transport"
    value = "1"
  }

  tags = var.tags
}

resource "aws_db_instance" "this" {
  identifier = "${var.name_prefix}-db"

  engine                     = "mysql"
  engine_version             = var.engine_version
  instance_class             = var.instance_class
  auto_minor_version_upgrade = true

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  port     = var.db_port

  # Aucun mot de passe dans le code : par défaut AWS le génère et le stocke
  # dans Secrets Manager (secret "rds!db-..."), avec rotation automatique.
  manage_master_user_password = var.manage_master_password ? true : null
  password                    = var.manage_master_password ? null : random_password.db[0].result

  db_subnet_group_name   = aws_db_subnet_group.this.name
  parameter_group_name   = aws_db_parameter_group.this.name
  vpc_security_group_ids = [var.db_security_group_id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period = var.backup_retention_period
  backup_window           = "02:00-03:00"
  maintenance_window      = "sun:03:30-sun:04:30"
  copy_tags_to_snapshot   = true

  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name_prefix}-db-final"

  apply_immediately = var.apply_immediately

  tags = merge(var.tags, { Name = "${var.name_prefix}-db" })
}
