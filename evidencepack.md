# Evidence Pack - Amazon Macie S3 Sensitive Data Detection

## Thong tin lab

- AWS Account ID: `938145531618`
- IAM user dang dung CLI: `arn:aws:iam::938145531618:user/terraform-cli-user`
- Region: `us-east-1`
- Stack name: `macie-s3-alerts-lab`
- S3 bucket: `macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z`
- SNS email: `nguyen229396@gmail.com`
- EventBridge rule: `macie-s3-alerts-macie-findings`
- Macie job ID: `1835fffeb7de67ce10456f6602389735`
- Macie finding ID: `8bb19e9036fb76fb839b9f2f59e1c091`

## Ket qua da lam duoc

- Da enable Amazon Macie thanh cong.
- Da tao S3 bucket bang CloudFormation.
- Da upload 3 sample files vao S3 bucket.
- Da tao SNS topic va email subscription.
- Da tao EventBridge rule de bat event `aws.macie` voi `detail-type` la `Macie Finding`.
- Da tao Amazon Macie one-time classification job.
- Macie da phat hien sensitive data trong S3 object.

## Evidence CLI commands

### 1. Kiem tra AWS identity

```powershell
aws sts get-caller-identity --output json
```

Ket qua can chup:

```json
{
    "UserId": "AIDA5U3OUY3RFS4NIRDH4",
    "Account": "938145531618",
    "Arn": "arn:aws:iam::938145531618:user/terraform-cli-user"
}
```

### 2. Kiem tra Amazon Macie da enabled

```powershell
aws macie2 get-macie-session --region us-east-1 --output json
```

Ket qua can thay:

```text
"status": "ENABLED"
"findingPublishingFrequency": "FIFTEEN_MINUTES"
"serviceRole": "arn:aws:iam::938145531618:role/aws-service-role/macie.amazonaws.com/AWSServiceRoleForAmazonMacie"
```

### 3. Kiem tra CloudFormation resources

```powershell
aws cloudformation describe-stack-resources --stack-name macie-s3-alerts-lab --region us-east-1 --output table
```

Ket qua can thay cac resource `CREATE_COMPLETE`:

```text
AWS::S3::Bucket
AWS::SNS::Topic
AWS::SNS::Subscription
AWS::SNS::TopicPolicy
AWS::Events::Rule
```

### 4. Kiem tra sample data trong S3

```powershell
aws s3 ls s3://macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z/sample-data/ --region us-east-1
```

Ket qua:

```text
customers.csv
employee-records.txt
payment-notes.json
```
![alt text](image.png)
### 5. Kiem tra Macie classification job

```powershell
aws macie2 describe-classification-job --job-id 1835fffeb7de67ce10456f6602389735 --region us-east-1 --output json
```

Ket qua can thay:

```text
"jobId": "1835fffeb7de67ce10456f6602389735"
"jobStatus": "RUNNING" hoac "COMPLETE"
"lastRunErrorStatus": { "code": "NONE" }
```

### 6. Kiem tra Macie finding

```powershell
aws macie2 list-findings --region us-east-1 --output json
```

Ket qua:

```json
{
    "findingIds": [
        "8bb19e9036fb76fb839b9f2f59e1c091"
    ]
}
```

Lay chi tiet finding:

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

### 7. Kiem tra EventBridge rule

```powershell
aws events describe-rule --name macie-s3-alerts-macie-findings --region us-east-1 --output json
```

Ket qua can thay:

```text
"State": "ENABLED"
"EventPattern": "{\"detail-type\":[\"Macie Finding\"],\"source\":[\"aws.macie\"]}"
```

### 8. Kiem tra SNS email subscription

```powershell
aws sns list-subscriptions-by-topic --topic-arn arn:aws:sns:us-east-1:938145531618:macie-s3-alerts-topic-938145531618-us-east-1 --region us-east-1 --output json
```

Hien tai subscription dang:

```text
"Endpoint": "nguyen229396@gmail.com"
"SubscriptionArn": "PendingConfirmation"
```

Can mo Gmail `nguyen229396@gmail.com` va bam **Confirm subscription** trong email tu AWS SNS. Sau khi confirm, chay lai lenh tren va chup man hinh khi `SubscriptionArn` khong con la `PendingConfirmation`.

## Huong dan chup anh evidence

Chup 8 anh sau de nop bai:

1. AWS Console > CloudFormation > stack `macie-s3-alerts-lab` > tab Resources, chup cac resource S3/SNS/EventBridge da tao.
2. AWS Console > S3 > bucket `macie-s3-alerts-lab-sensitivedatabucket-zqquiakxqa8z` > folder `sample-data`, chup 3 files sample.
3. AWS Console > Amazon Macie > Settings hoac Summary, chup trang thai Macie enabled.
4. AWS Console > Amazon Macie > Jobs, chup job `macie-sensitive-data-s3-lab-20260619163251`.
5. AWS Console > Amazon Macie > Findings, chup finding `The S3 object contains personal information`.
6. Mo chi tiet finding va chup cac thong tin: object `sample-data/employee-records.txt`, severity `High`, sensitive data type `USA_SOCIAL_SECURITY_NUMBER`.
7. AWS Console > EventBridge > Rules > `macie-s3-alerts-macie-findings`, chup event pattern co `aws.macie` va target la SNS topic.
8. AWS Console > SNS > Subscriptions, chup email `nguyen229396@gmail.com`. Neu chua confirm thi chup `PendingConfirmation`; neu da confirm thi chup ARN subscription.

## Luu y quan trong

- Macie finding da tao thanh cong, nen phan detect sensitive data da hoan thanh.
- Email alert qua SNS chi gui duoc sau khi Gmail bam **Confirm subscription**.
- Neu can tao them finding de test email sau khi confirm SNS, upload them file sensitive data moi len S3 va tao Macie job moi.
