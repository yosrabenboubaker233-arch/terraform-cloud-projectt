<#
.SYNOPSIS
  Test de répartition : appelle l'URL de l'ALB plusieurs fois et compte les hôtes.
.EXAMPLE
  .\scripts\test-load-balancing.ps1 -Environment dev -Count 20
#>
param(
  [ValidateSet("dev", "test", "prod")][string]$Environment = "dev",
  [int]$Count = 20
)

$url = terraform -chdir="environments/$Environment" output -raw app_url
Write-Host "URL testée : $url`n"

$hosts = @{}
for ($i = 1; $i -le $Count; $i++) {
  try {
    $page = (Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 5).Content
    $id = [regex]::Match($page, 'Instance : <strong>([^<]+)').Groups[1].Value
    $az = [regex]::Match($page, 'Zone : <strong>([^<]+)').Groups[1].Value
    $key = "$id ($az)"
    $hosts[$key] = 1 + [int]$hosts[$key]
    Write-Host ("{0,3}. {1}" -f $i, $key)
  } catch {
    Write-Host ("{0,3}. ERREUR : {1}" -f $i, $_.Exception.Message) -ForegroundColor Red
  }
  Start-Sleep -Milliseconds 300
}

Write-Host "`nRépartition :"
$hosts.GetEnumerator() | Sort-Object Name | Format-Table Name, Value -AutoSize
if ($hosts.Count -ge 2) { Write-Host "OK : plusieurs hôtes observés." -ForegroundColor Green }
else { Write-Host "ATTENTION : un seul hôte observé." -ForegroundColor Yellow }
