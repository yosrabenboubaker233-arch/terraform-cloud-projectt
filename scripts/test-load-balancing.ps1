<#
.SYNOPSIS
  Test de repartition : appelle l'URL de l'ALB plusieurs fois et compte les instances qui repondent.
.EXAMPLE
  .\scripts\test-load-balancing.ps1 -Environment dev -Count 20
.NOTES
  Utilise curl.exe (integre a Windows 10/11) : plus fiable que Invoke-WebRequest
  de Windows PowerShell 5.1, et une nouvelle connexion est ouverte a chaque appel.
#>
param(
  [ValidateSet("dev", "test", "prod")][string]$Environment = "dev",
  [int]$Count = 20
)

$url = terraform -chdir="environments/$Environment" output -raw app_url
Write-Host "URL testee : $url`n"

$hosts = @{}
for ($i = 1; $i -le $Count; $i++) {
  $page = (& curl.exe -s --max-time 10 $url) -join "`n"
  if ($LASTEXITCODE -ne 0 -or -not $page) {
    Write-Host ("{0,3}. ERREUR (code curl {1})" -f $i, $LASTEXITCODE) -ForegroundColor Red
  } else {
    $id = [regex]::Match($page, 'Instance : <strong>([^<]+)').Groups[1].Value
    $az = [regex]::Match($page, 'Zone : <strong>([^<]+)').Groups[1].Value
    $key = "$id ($az)"
    $hosts[$key] = 1 + [int]$hosts[$key]
    Write-Host ("{0,3}. {1}" -f $i, $key)
  }
  Start-Sleep -Milliseconds 300
}

Write-Host "`nRepartition :"
$hosts.GetEnumerator() | Sort-Object Name | Format-Table @{L = "Instance (zone)"; E = { $_.Name } }, @{L = "Reponses"; E = { $_.Value } } -AutoSize
if ($hosts.Count -ge 2) { Write-Host "OK : plusieurs instances observees, la charge est repartie." -ForegroundColor Green }
else { Write-Host "ATTENTION : une seule instance observee." -ForegroundColor Yellow }
