# Backend distant S3 : état chiffré, versionné, verrouillé, une clé par environnement.
# Le bucket est créé au préalable par le dossier bootstrap/.
terraform {
  backend "s3" {
    bucket       = "cloud5-tfstate-763196569182"
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # verrouillage natif S3 (Terraform >= 1.10)
  }
}
