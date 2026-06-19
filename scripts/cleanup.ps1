param(
    [string]$AwsRegion = "us-east-1",
    [string]$StackName = "macie-s3-alerts-lab",
    [string]$JobName = "macie-sensitive-data-s3-lab"
)

$ErrorActionPreference = "Stop"

$bucketName = aws cloudformation describe-stacks `
    --stack-name $StackName `
    --region $AwsRegion `
    --query "Stacks[0].Outputs[?OutputKey=='BucketName'].OutputValue | [0]" `
    --output text

if (-not [string]::IsNullOrWhiteSpace($bucketName) -and $bucketName -ne "None") {
    aws s3 rm "s3://$bucketName" --recursive --region $AwsRegion
}

$jobId = aws macie2 list-classification-jobs `
    --region $AwsRegion `
    --query "items[?name=='$JobName'].jobId | [0]" `
    --output text 2>$null

if (-not [string]::IsNullOrWhiteSpace($jobId) -and $jobId -ne "None") {
    aws macie2 cancel-classification-job --job-id $jobId --region $AwsRegion 2>$null
}

aws cloudformation delete-stack --stack-name $StackName --region $AwsRegion
aws cloudformation wait stack-delete-complete --stack-name $StackName --region $AwsRegion

Write-Host "Cleanup complete."
