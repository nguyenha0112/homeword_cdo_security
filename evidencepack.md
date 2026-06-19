# Evidence Pack - Amazon Macie S3 Sensitive Data Detection

## Lab Information

- Lab: Detect sensitive data in Amazon S3 buckets and send notifications using Amazon Macie
- AWS Account ID: `938145531618`
- Region: `us-east-1`
- Stack name: `macie-s3-alerts-lab`
- S3 bucket: `macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z`
- SNS email: `nguyen229396@gmail.com`
- EventBridge rule: `macie-s3-alerts-macie-findings`
- Macie job ID: `1835fffeb7de67ce10456f6602389735`
- Macie finding ID: `8bb19e9036fb76fb839b9f2f59e1c091`

## Completed Work

- Enabled Amazon Macie.
- Created the S3 bucket, SNS topic, SNS email subscription, and EventBridge rule with CloudFormation.
- Uploaded sample files to the S3 bucket.
- Created a one-time Amazon Macie classification job.
- Verified that Macie detected sensitive data in the S3 object.
- Verified that the EventBridge rule sends Macie findings to SNS.

## Evidence Screenshots

### 1. CloudFormation Resources

The CloudFormation stack `macie-s3-alerts-lab` created the required AWS resources successfully.

![CloudFormation resources](evidence-images/01-cloudformation-resources.png)

### 2. S3 Sample Files

The S3 bucket contains the sample files used for sensitive data scanning.

![S3 sample files](evidence-images/02-s3-sample-files.png)

### 3. Amazon Macie Summary

Amazon Macie is enabled in `us-east-1`.

![Amazon Macie summary](evidence-images/03-macie-summary.png)

### 4. Macie Classification Job

The Macie classification job completed successfully.

![Macie classification job](evidence-images/04-macie-job.png)

### 5. Macie Finding

Macie detected sensitive data with severity `High` in `sample-data/employee-records.txt`.

![Macie finding](evidence-images/05-macie-finding.png)

### 6. EventBridge Rule

The EventBridge rule is enabled and matches Amazon Macie findings.

![EventBridge rule](evidence-images/07-eventbridge-rule.png)

### 7. SNS Email Subscription

The SNS email subscription was created for `nguyen229396@gmail.com`.

![SNS subscription](evidence-images/08-sns-subscription.png)
