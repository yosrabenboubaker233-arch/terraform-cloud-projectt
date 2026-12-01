<#
.SYNOPSIS
  Test d'Auto Scaling : modifie temporairement la capacité souhaitée de l'ASG.
.EXAMPLE
  .\scripts\test-scaling.ps1 -Environment dev -Desired 3
.NOTES
  Le prochain "terraform apply" remet la capacité à la valeur de terraform.tfvars.
#>
param(
  [ValidateSet("dev", "test", "prod")][string]$Environment = "dev",
  [int]$Desired = 3,
  [int]$WaitSeconds = 240
)

$asg = terraform -chdir="environments/$Environment" output -raw autoscaling_group_name
Write-Host "Capacité souhaitée de $asg -> $Desired"
aws autoscaling set-desired-capacity --auto-scaling-group-name $asg --desired-capacity $Desired

Write-Host "Attente de $WaitSeconds s ..."
Start-Sleep -Seconds $WaitSeconds

aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names $asg `
  --query "AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]" --output table
