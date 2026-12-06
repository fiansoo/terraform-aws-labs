# Day 3 — VPC and S3

## What I built

S3 bucket using Terraform.

## Run

Configure AWS credentials, then:
terraform init
terraform plan
terraform apply

## Verification

Checked that both resources existed in AWS.
Ran terraform plan again and confirmed no changes.

## What I learned

- **AWS Provider & IAM Auth:** Created an IAM user with CLI access keys (understanding the difference between IAM users and roles) and aligned the AWS CLI and Terraform provider region (`eu-north-1`).
- **S3 Naming Constraints:** Learned that S3 bucket names are globally unique across all AWS accounts, and switched from `bucket` to `bucket_prefix` to avoid `BucketAlreadyExists` and `InvalidBucketName` errors.

## Cleanup

terraform destroy
