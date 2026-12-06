# Day 4 — Remote State with S3 Backend

## What I built

Configured an S3 remote backend to store and lock Terraform state (`dev/terraform.tfstate`) with encryption enabled, linked to an S3 bucket resource.

## Run

Configure AWS credentials and ensure the state bucket (`aws-s3-state-bucket-123`) exists, then:

```bash
terraform init
terraform plan
terraform apply
terrform state list
terraform state show <resource name>
terraform state rm <resource_name>
```
