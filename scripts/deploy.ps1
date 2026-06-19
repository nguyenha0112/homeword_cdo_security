param(
    [Parameter(Mandatory = $true)]
    [string]$EmailAddress,

    [string]$AwsRegion = "us-east-1",
    [string]$StackName = "macie-s3-alerts-lab",
    [string]$ProjectName = "macie-s3-alerts",
    [ValidateSet("true", "false")]
    [string]$EnableMacie = "true"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$template = Join-Path $root "infrastructure\macie-s3-alerts.yaml"

aws cloudformation deploy `
    --stack-name $StackName `
    --template-file $template `
    --parameter-overrides EmailAddress=$EmailAddress ProjectName=$ProjectName EnableMacie=$EnableMacie `
    --region $AwsRegion `
    --capabilities CAPABILITY_NAMED_IAM

aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $AwsRegion `
    --query "Stacks[0].Outputs" `
    --output table

Write-Host ""
Write-Host "Deployment complete. Confirm the SNS subscription email before running the Macie job."
