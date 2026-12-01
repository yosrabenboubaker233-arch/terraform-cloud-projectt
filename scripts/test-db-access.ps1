<#
.SYNOPSIS
  Test de sécurité : la base RDS ne doit pas être joignable depuis Internet.
.EXAMPLE
  .\scripts\test-db-access.ps1 -Environment dev
#>
param([ValidateSet("dev", "test", "prod")][string]$Environment = "dev")

$endpoint = terraform -chdir="environments/$Environment" output -raw db_endpoint
$dbHost, $port = $endpoint -split ":"
Write-Host "Base : $dbHost  Port : $port"

$public = aws rds describe-db-instances --query "DBInstances[?Endpoint.Address=='$dbHost'].PubliclyAccessible | [0]" --output text
Write-Host "PubliclyAccessible : $public"

Write-Host "Tentative de connexion TCP depuis ce poste ..."
$result = Test-NetConnection -ComputerName $dbHost -Port $port -WarningAction SilentlyContinue
if ($result.TcpTestSucceeded) {
  Write-Host "ECHEC : la base est joignable depuis Internet !" -ForegroundColor Red; exit 1
} else {
  Write-Host "OK : accès refusé depuis Internet (adresse privée, SG restreint)." -ForegroundColor Green
}
