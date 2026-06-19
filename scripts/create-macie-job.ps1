param(
    [string]$AwsRegion = "us-east-1",
    [string]$StackName = "macie-s3-alerts-lab",
    [string]$JobName = "macie-sensitive-data-s3-lab"
)

$ErrorActionPreference = "Stop"

$identity = aws sts get-caller-identity --output json | ConvertFrom-Json
$accountId = $identity.Account

$bucketName = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $AwsRegion `
    --query "Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue | [0]" `
    --output text

if ([string]::IsNullOrWhiteSpace($bucketName) -or $bucketName -eq "None") {
    throw "Could not find BucketName output in stack $StackName."
}

$s3JobDefinition = @{
    bucketDefinitions = @(
        @{
            accountId = $accountId
            buckets = @($bucketName)
        }
    )
} | ConvertTo-Json -Depth 6

$jobDefinitionFile = Join-Path $env:TEMP "$JobName-s3-job-definition.json"
$s3JobDefinition | Set-Content -Path $jobDefinitionFile -Encoding ascii

aws macie2 create-classification-job `
    --region $AwsRegion `
    --name $JobName `
    --job-type ONE_TIME `
    --s3-job-definition "file://$jobDefinitionFile" `
    --description "One-time Macie scan for the S3 sensitive data lab."

if ($LASTEXITCODE -ne 0) {
    throw "Macie classification job was not created. AWS CLI exit code: $LASTEXITCODE"
}

Write-Host ""
Write-Host "Macie classification job created for bucket $bucketName."
Write-Host "Wait a few minutes, then open Amazon Macie > Findings or check your SNS email alert."
