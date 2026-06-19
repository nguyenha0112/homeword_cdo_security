# Evidence Pack - Detect Sensitive Data in Amazon S3 with Amazon Macie

## Thong tin bai tap

- Ten bai: Detect sensitive data in Amazon S3 buckets and send notifications using Amazon Macie
- AWS Account ID: `938145531618`
- IAM user: `arn:aws:iam::938145531618:user/terraform-cli-user`
- Region: `us-east-1`
- Stack name: `macie-s3-alerts-lab`
- S3 bucket: `macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z`
- SNS email: `nguyen229396@gmail.com`
- EventBridge rule: `macie-s3-alerts-macie-findings`
- Macie job ID: `1835fffeb7de67ce10456f6602389735`
- Macie finding ID: `8bb19e9036fb76fb839b9f2f59e1c091`

## Mo ta lab

Lab nay tao mot S3 bucket, upload cac file sample co du lieu nhay cam gia lap, dung Amazon Macie de quet bucket, tao finding khi phat hien sensitive data, va dung EventBridge + SNS de gui thong bao qua email.

## Ket qua da thuc hien

- Da enable Amazon Macie.
- Da tao S3 bucket bang CloudFormation.
- Da upload 3 sample files vao S3 bucket.
- Da tao SNS topic va email subscription.
- Da tao EventBridge rule bat event `aws.macie` voi `detail-type` la `Macie Finding`.
- Da tao Amazon Macie one-time classification job.
- Macie da phat hien sensitive data trong S3 object.

## Link mo nhanh de chup proof

Mo cac link ben duoi, chup man hinh tung phan, gui anh cho toi de toi dan vao file nay.

1. CloudFormation stack resources  
   https://us-east-1.console.aws.amazon.com/cloudformation/home?region=us-east-1#/stacks/resources?stackId=macie-s3-alerts-lab

2. S3 bucket sample data  
   https://s3.console.aws.amazon.com/s3/buckets/macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z?region=us-east-1&bucketType=general&prefix=sample-data/

3. Amazon Macie summary/settings  
   https://us-east-1.console.aws.amazon.com/macie/home?region=us-east-1

4. Amazon Macie jobs  
   https://us-east-1.console.aws.amazon.com/macie/home?region=us-east-1#jobs

5. Amazon Macie findings  
   https://us-east-1.console.aws.amazon.com/macie/home?region=us-east-1#findings

6. EventBridge rule  
   https://us-east-1.console.aws.amazon.com/events/home?region=us-east-1#/eventbus/default/rules/macie-s3-alerts-macie-findings

7. SNS subscriptions  
   https://us-east-1.console.aws.amazon.com/sns/v3/home?region=us-east-1#/subscriptions

## Evidence screenshots

### 1. CloudFormation resources

Proof can chup: stack `macie-s3-alerts-lab` co cac resource S3, SNS, EventBridge tao thanh cong.

![CloudFormation resources](evidence-images/01-cloudformation-resources.png)

### 2. S3 sample files

Proof can chup: bucket `macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z` co folder `sample-data` va 3 file:

- `customers.csv`
- `employee-records.txt`
- `payment-notes.json`

![S3 sample files](evidence-images/02-s3-sample-files.png)

### 3. Amazon Macie enabled

Proof can chup: Amazon Macie dang enabled trong region `us-east-1`.

![Amazon Macie summary](evidence-images/03-macie-summary.png)

### 4. Macie classification job

Proof can chup: classification job ID `1835fffeb7de67ce10456f6602389735`, status `RUNNING` hoac `COMPLETE`, error status `NONE`.

![Macie classification job](evidence-images/04-macie-job.png)

### 5. Macie finding

Proof can chup: Macie finding co title `The S3 object contains personal information`.

![Macie finding](evidence-images/05-macie-finding.png)

### 6. Macie finding detail

Proof can chup cac thong tin quan trong:

- Finding type: `SensitiveData:S3Object/Personal`
- Severity: `High`
- Object key: `sample-data/employee-records.txt`
- Sensitive data type: `USA_SOCIAL_SECURITY_NUMBER`

![Macie finding detail](evidence-images/05-macie-finding.png)

Ghi chu: anh hien tai chung minh finding type `SensitiveData:S3Object/Personal`, severity `High`, va object bi anh huong `sample-data/employee-records.txt`. Neu can them proof chi tiet hon, chup man hinh sau khi click vao finding.

### 7. EventBridge rule

Proof can chup: rule `macie-s3-alerts-macie-findings` dang `ENABLED`, event pattern co `source: aws.macie` va `detail-type: Macie Finding`, target la SNS topic.

![EventBridge rule](evidence-images/07-eventbridge-rule.png)

### 8. SNS email subscription

Proof can chup: email endpoint `nguyen229396@gmail.com`. Neu chua bam confirm trong Gmail thi trang thai co the la `PendingConfirmation`; neu da confirm thi se hien subscription ARN.

![SNS subscription](evidence-images/08-sns-subscription.png)

## Evidence CLI

### AWS identity

```powershell
aws sts get-caller-identity --output json
```

```json
{
  "UserId": "AIDA5U3OUY3RFS4NIRDH4",
  "Account": "938145531618",
  "Arn": "arn:aws:iam::938145531618:user/terraform-cli-user"
}
```

### Macie session

```powershell
aws macie2 get-macie-session --region us-east-1 --output json
```

Ket qua can thay:

```text
"status": "ENABLED"
"findingPublishingFrequency": "FIFTEEN_MINUTES"
```

### S3 sample data

```powershell
aws s3 ls s3://macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z/sample-data/ --region us-east-1
```

```text
customers.csv
employee-records.txt
payment-notes.json
```

### Macie finding

```powershell
aws macie2 list-findings --region us-east-1 --output json
```

```json
{
  "findingIds": [
    "8bb19e9036fb76fb839b9f2f59e1c091"
  ]
}
```

```powershell
aws macie2 get-findings --finding-ids 8bb19e9036fb76fb839b9f2f59e1c091 --region us-east-1 --output json
```

Ket qua quan trong:

```text
"type": "SensitiveData:S3Object/Personal"
"title": "The S3 object contains personal information"
"severity": { "description": "High" }
"key": "sample-data/employee-records.txt"
"type": "USA_SOCIAL_SECURITY_NUMBER"
```

## Ghi chu

- Phan detect sensitive data da hoan thanh vi Macie da tao finding.
- Email alert qua SNS chi gui duoc sau khi bam **Confirm subscription** trong Gmail.
- Neu can test lai email alert, confirm SNS truoc, upload file sensitive data moi vao S3, roi tao Macie job moi.
