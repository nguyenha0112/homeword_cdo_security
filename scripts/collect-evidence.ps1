param(
    [string]$AwsRegion = "us-east-1",
    [string]$StackName = "macie-s3-alerts-lab"
)

$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$evidenceDir = Join-Path $root "evidence"
New-Item -ItemType Directory -Force -Path $evidenceDir | Out-Null

function Save-Command {
    param(
        [string]$Name,
        [string]$Command
    )

    $path = Join-Path $evidenceDir $Name
    "COMMAND: $Command" | Set-Content -Path $path -Encoding ascii
    "" | Add-Content -Path $path -Encoding ascii
    Invoke-Expression "$Command 2>&1" | Out-String | Add-Content -Path $path -Encoding ascii
}

Save-Command "01-caller-identity.txt" "aws sts get-caller-identity --output json"
Save-Command "02-stack-status.txt" "aws cloudformation describe-stacks --stack-name $StackName --region $AwsRegion --output json"
Save-Command "03-stack-resources.txt" "aws cloudformation describe-stack-resources --stack-name $StackName --region $AwsRegion --output table"
Save-Command "04-s3-objects.txt" "aws s3 ls s3://`$(aws cloudformation describe-stacks --stack-name $StackName --region $AwsRegion --query `"Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue | [0]`" --output text)/sample-data/ --region $AwsRegion"
Save-Command "05-macie-enable-error.txt" "aws macie2 enable-macie --region $AwsRegion"
Save-Command "06-macie-list-findings.txt" "aws macie2 list-findings --region $AwsRegion"

Write-Host "Evidence files saved to $evidenceDir"
