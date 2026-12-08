# Day 11-12: Terraform Built-in Functions

Hands-on lab using Terraform built-in functions to load JSON configuration, normalize inputs in `locals`, validate constraints, and provision AWS S3 and Secrets Manager resources in `eu-north-1`.

## What I Built & Learned

- **Safe JSON Loading & Merging:** Checked file presence and content with `fileexists`, `file`, `trimspace`, `length`, `jsondecode`, and `merge` against `default_config` so missing files or keys fall back cleanly.
- **String, Collection & Numeric Transforms:** Normalized project/environment names and S3 prefixes with `lower`, `replace`, `trim`, `substr`, `split`, `join`, `toset`, and `for` expressions, and summarized credit adjustments with `sum`, `max` (guarded for empty lists), and `abs`.
- **Validation & AWS Resources:** Checked suffix/pattern rules (`endswith`, `can`, `regex`, `lifecycle` `precondition`), formatted timestamps (`formatdate`, `timestamp`), tagged resources via `merge`, and wired `aws_s3_bucket` plus `aws_secretsmanager_secret` / `aws_secretsmanager_secret_version` (`jsonencode`) in `main.tf`.

## Workflow

```bash
terraform validate
terraform plan
terraform apply -auto-approve
terraform output
terraform destroy -auto-approve
```
