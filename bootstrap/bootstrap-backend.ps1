<#
.SYNOPSIS
  Bootstrap : crée et sécurise les buckets S3 nécessaires AVANT Terraform.
    - cloud5-tfstate-<compte>          : backend distant de l'état Terraform
    - cloud5-<env>-assets-<compte>     : bucket de ressources de chaque environnement

.DESCRIPTION
  Pourquoi un script AWS CLI et pas Terraform ?
  Dans l'AWS Academy Learner Lab, une politique d'organisation (SCP) interdit
  s3:GetBucketObjectLockConfiguration. La ressource Terraform aws_s3_bucket
  appelle cette API après chaque création ou lecture : elle échoue toujours.
  Les buckets sont donc créés ici ; leur sécurité (versioning, chiffrement,
  blocage public, TLS, cycle de vie) est appliquée par ce script, puis gérée
  par Terraform pour les buckets "assets" (module storage).

  Le script est idempotent : on peut le relancer sans risque.

.EXAMPLE
  .\bootstrap\bootstrap-backend.ps1
#>
param(
  [string]$Project = "cloud5",
  [string]$Region = "us-east-1",
  [string]$Owner = "yosra",
  [string[]]$Environments = @("dev", "test", "prod")
)

function Invoke-Aws {
  & aws @args
  if ($LASTEXITCODE -ne 0) { throw "Échec de la commande : aws $($args -join ' ')" }
}

function Write-JsonFile([string]$Json) {
  $path = [IO.Path]::GetTempFileName()
  [IO.File]::WriteAllText($path, $Json) # UTF-8 sans BOM
  return "file://$path"
}

function New-SecureBucket([string]$Name, [string]$Environment) {
  Write-Host "`n== $Name" -ForegroundColor Cyan

  & aws s3api head-bucket --bucket $Name 2>$null
  if ($LASTEXITCODE -eq 0) {
    Write-Host "   existe déjà"
  } else {
    Invoke-Aws s3api create-bucket --bucket $Name --region $Region | Out-Null
    Invoke-Aws s3api wait bucket-exists --bucket $Name
    Write-Host "   créé"
  }

  # Blocage total de l'accès public
  Invoke-Aws s3api put-public-access-block --bucket $Name `
    --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

  # ACL désactivées
  Invoke-Aws s3api put-bucket-ownership-controls --bucket $Name `
    --ownership-controls (Write-JsonFile '{"Rules":[{"ObjectOwnership":"BucketOwnerEnforced"}]}')

  # Versioning
  Invoke-Aws s3api put-bucket-versioning --bucket $Name --versioning-configuration Status=Enabled

  # Chiffrement SSE-S3
  Invoke-Aws s3api put-bucket-encryption --bucket $Name `
    --server-side-encryption-configuration (Write-JsonFile '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"},"BucketKeyEnabled":true}]}')

  # Refus des requêtes non chiffrées (HTTP)
  $policy = @"
{"Version":"2012-10-17","Statement":[{"Sid":"DenyInsecureTransport","Effect":"Deny","Principal":"*","Action":"s3:*",
"Resource":["arn:aws:s3:::$Name","arn:aws:s3:::$Name/*"],"Condition":{"Bool":{"aws:SecureTransport":"false"}}}]}
"@
  Invoke-Aws s3api put-bucket-policy --bucket $Name --policy (Write-JsonFile $policy)

  # Expiration des anciennes versions après 90 jours
  Invoke-Aws s3api put-bucket-lifecycle-configuration --bucket $Name `
    --lifecycle-configuration (Write-JsonFile '{"Rules":[{"ID":"anciennes-versions","Status":"Enabled","Filter":{},"NoncurrentVersionExpiration":{"NoncurrentDays":90}}]}')

  # Tags obligatoires
  $tags = "TagSet=[{Key=Project,Value=$Project},{Key=Environment,Value=$Environment},{Key=Owner,Value=$Owner},{Key=ManagedBy,Value=bootstrap-script}]"
  Invoke-Aws s3api put-bucket-tagging --bucket $Name --tagging $tags

  Write-Host "   sécurisé : accès public bloqué, versioning, chiffrement, TLS, cycle de vie" -ForegroundColor Green
}

$account = (aws sts get-caller-identity --query Account --output text)
if ($LASTEXITCODE -ne 0 -or -not $account) { throw "Pas de connexion AWS : lancer 'aws sts get-caller-identity'." }
$account = $account.Trim()
Write-Host "Compte AWS : $account  |  Région : $Region"

New-SecureBucket -Name "$Project-tfstate-$account" -Environment "shared"
foreach ($e in $Environments) {
  New-SecureBucket -Name "$Project-$e-assets-$account" -Environment $e
}

Write-Host "`nBackend à utiliser dans environments/*/backend.tf : bucket = `"$Project-tfstate-$account`"" -ForegroundColor Yellow
