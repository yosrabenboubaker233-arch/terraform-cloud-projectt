<#
.SYNOPSIS
  Test de panne : arrete une instance de l'ASG et verifie que le service reste disponible.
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
Write-Host "Arret de l'instance $victim ..." -ForegroundColor Yellow
aws ec2 stop-instances --instance-ids $victim | Out-Null

$ok = 0; $ko = 0
$end = (Get-Date).AddSeconds($DurationSeconds)
while ((Get-Date) -lt $end) {
  $code = & curl.exe -s -o NUL -w "%{http_code}" --max-time 5 $url
  if ($code -eq "200") { $ok++ } else { $ko++ }
  Write-Host -NoNewline "`rReponses OK : $ok   Echecs : $ko   "
  Start-Sleep -Seconds 1
}

Write-Host "`n`nEtat de l'ASG apres le test :"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $asg `
  --query "AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]" --output table

$rate = [math]::Round(100 * $ok / [math]::Max(1, $ok + $ko), 1)
Write-Host "Disponibilite pendant la panne : $rate %" -ForegroundColor Green
Write-Host "L'ASG remplace automatiquement l'instance arretee (health check ELB)."
