param(
    [string]$AwsRegion = "us-east-1",
    [ValidateSet("true", "false")]
    [string]$EnableMacie = "true"
)

$ErrorActionPreference = "Stop"

& "$PSScriptRoot\deploy.ps1" `
    -EmailAddress "nguyen229396@gmail.com" `
    -AwsRegion $AwsRegion `
    -EnableMacie $EnableMacie
