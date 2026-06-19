# Hand-ons: Detect sensitive data in Amazon S3 buckets and send notifications using Amazon Macie

Lab nay tao mot S3 bucket, upload cac file mau co du lieu nhay cam gia lap, bat Amazon Macie, tao classification job de quet bucket, va gui alert qua email bang EventBridge + SNS khi Macie tao finding.

## Kien truc

1. User dang nhap AWS Management Console hoac dung AWS CLI.
2. CloudFormation tao S3 bucket, SNS topic, SNS email subscription, EventBridge rule va bat Amazon Macie.
3. Script upload sample files vao S3 bucket.
4. Script tao Amazon Macie classification job.
5. Khi Macie phat hien sensitive data, Macie publish finding len EventBridge.
6. EventBridge match event source `aws.macie` va `detail-type` la `Macie Finding`, sau do gui notification den SNS.
7. SNS gui email alert den dia chi da dang ky.

## Dieu kien truoc khi lam

- AWS CLI da cai dat va da login bang `aws configure` hoac AWS SSO.
- IAM user/role co quyen tao CloudFormation, S3, SNS, EventBridge va Macie.
- Macie co the phat sinh chi phi. Sau lab hay chay buoc cleanup.
- Email nhan alert phai bam link Confirm subscription cua SNS.

## Cau truc thu muc

```text
.
|-- infrastructure/
|   `-- macie-s3-alerts.yaml
|-- sample-data/
|   |-- customers.csv
|   |-- employee-records.txt
|   `-- payment-notes.json
|-- scripts/
|   |-- cleanup.ps1
|   |-- create-macie-job.ps1
|   |-- deploy.ps1
|   `-- upload-samples.ps1
`-- README.md
```

## Buoc 1: Deploy infrastructure

Thay email bang email cua ban:

```powershell
.\scripts\deploy.ps1 -EmailAddress "your-email@example.com" -AwsRegion "us-east-1"
```

Sau khi deploy xong, vao email va bam **Confirm subscription** tu AWS SNS.

Neu tai khoan AWS bao loi `SubscriptionRequiredException` voi Amazon Macie, root account chua subscribe Macie. Khi do co the deploy phan ha tang con lai de lay evidence:

```powershell
.\scripts\deploy-my-email.ps1 -AwsRegion "us-east-1" -EnableMacie false
```

Che do nay tao S3, SNS va EventBridge. Macie job van se can root/account owner bat Macie truoc khi chay duoc.

## Buoc 2: Upload sample files len S3

```powershell
.\scripts\upload-samples.ps1 -AwsRegion "us-east-1"
```

## Buoc 3: Tao Macie classification job

```powershell
.\scripts\create-macie-job.ps1 -AwsRegion "us-east-1"
```

Job co the mat vai phut. Vao AWS Console:

- Amazon Macie > Jobs: kiem tra job da chay.
- Amazon Macie > Findings: xem cac finding ve sensitive data.
- Email: kiem tra notification tu SNS.

## Kiem tra bang AWS CLI

Lay danh sach findings:

```powershell
aws macie2 list-findings --region us-east-1
```

Lay chi tiet finding dau tien:

```powershell
$findingId = (aws macie2 list-findings --region us-east-1 | ConvertFrom-Json).findingIds[0]
aws macie2 get-findings --finding-ids $findingId --region us-east-1
```

## Cleanup

Xoa Macie job, lam rong bucket va xoa CloudFormation stack:

```powershell
.\scripts\cleanup.ps1 -AwsRegion "us-east-1"
```

Neu khong can dung Macie nua, co the tat Macie trong AWS Console hoac chay:

```powershell
aws macie2 disable-macie --region us-east-1
```

## Ghi chu nop bai

Anh/chị co the chup man hinh cac phan sau:

- CloudFormation stack tao thanh cong.
- S3 bucket co 3 file sample.
- Macie classification job status la Complete.
- Macie Findings co finding sensitive data.
- Email alert tu SNS.

## Tai lieu AWS da dung

- AWS::Macie::Session: https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-resource-macie-session.html
- Processing Macie findings with EventBridge: https://docs.aws.amazon.com/macie/latest/user/findings-monitor-events-eventbridge.html
- Amazon Macie EventBridge events: https://docs.aws.amazon.com/eventbridge/latest/ref/events-ref-macie.html
- AWS::Events::Rule SNS target pattern: https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-resource-events-rule.html
