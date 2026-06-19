param(
    [string]$AwsRegion = "us-east-1",
    [string]$StackName = "macie-s3-alerts-lab"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$sampleData = Join-Path $root "sample-data"

$bucketName = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $AwsRegion `
    --query "Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue | [0]" `
    --output text

if ([string]::IsNullOrWhiteSpace($bucketName) -or $bucketName -eq "None") {
    throw "Could not find BucketName output in stack $StackName."
}

aws s3 sync $sampleData "s3://$bucketName/sample-data/" --region $AwsRegion

Write-Host "Uploaded sample files to s3://$bucketName/sample-data/"
