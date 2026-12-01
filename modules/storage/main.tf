###############################################################################
# Module storage : sécurité du bucket S3 de l'environnement
# (versioning, chiffrement, blocage d'accès public, TLS, cycle de vie).
#
# Adaptation AWS Academy Learner Lab : le bucket est créé par
# bootstrap/bootstrap-backend.ps1, car la ressource aws_s3_bucket appelle
# s3:GetBucketObjectLockConfiguration, interdite par une SCP du lab.
# Ici, le bucket est lu par un data source et Terraform gère sa configuration.
###############################################################################

data "aws_caller_identity" "current" {}

locals {
  bucket_name = "${var.name_prefix}-${var.bucket_suffix}-${data.aws_caller_identity.current.account_id}"
}

data "aws_s3_bucket" "this" {
  bucket = local.bucket_name
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = data.aws_s3_bucket.this.id

  rule {
    object_ownership = "BucketOwnerEnforced" # ACL désactivées
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = data.aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = data.aws_s3_bucket.this.id

  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = data.aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# Refuser toute requête non chiffrée en transit (HTTP)
data "aws_iam_policy_document" "tls_only" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      data.aws_s3_bucket.this.arn,
      "${data.aws_s3_bucket.this.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = data.aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.tls_only.json

  depends_on = [aws_s3_bucket_public_access_block.this]
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = data.aws_s3_bucket.this.id

  rule {
    id     = "transition-et-expiration"
    status = "Enabled"

    filter {}

    transition {
      days          = var.transition_to_ia_days
      storage_class = "STANDARD_IA"
    }

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}
