<#
.SYNOPSIS
  Test de panne : arrête une instance de l'ASG et vérifie que le service reste disponible.
.EXAMPLE
  .\scripts\test-failover.ps1 -Environment dev -DurationSeconds 180
#>
param(
  [ValidateSet("dev", "test", "prod")][string]$Environment = "dev",
  [int]$DurationSeconds = 180
)

$url = terraform -chdir="environments/$Environment" output -raw app_url
$asg = terraform -chdir="environments/$Environment" output -raw autoscaling_group_name

$ids = (aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $asg `
  --query "AutoScalingGroups[0].Instances[].InstanceId" --output text) -split "\s+" | Where-Object { $_ }
Write-Host "Instances de $asg : $($ids -join ', ')"
if ($ids.Count -lt 2) { Write-Error "Il faut au moins 2 instances pour ce test."; exit 1 }

$victim = $ids[0]
Write-Host "Arrêt de l'instance $victim ..." -ForegroundColor Yellow
aws ec2 stop-instances --instance-ids $victim | Out-Null

$ok = 0; $ko = 0
$end = (Get-Date).AddSeconds($DurationSeconds)
while ((Get-Date) -lt $end) {
  try {
    $code = (Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 5).StatusCode
    if ($code -eq 200) { $ok++ } else { $ko++ }
  } catch { $ko++ }
  Write-Host -NoNewline "`rRéponses OK : $ok   Échecs : $ko"
  Start-Sleep -Seconds 1
}

Write-Host "`n`nÉtat de l'ASG après le test :"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $asg `
  --query "AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]" --output table

$rate = [math]::Round(100 * $ok / [math]::Max(1, $ok + $ko), 1)
Write-Host "Disponibilité pendant la panne : $rate %"
Write-Host "L'ASG remplace automatiquement l'instance arrêtée (health check ELB)."
