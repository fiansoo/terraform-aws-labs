# Day 16: Terraform AWS IAM User & Group Management

This lab provisions AWS IAM users, console login profiles, IAM groups, group memberships, and least-privilege IAM policies from a CSV inventory (`users.csv`) using Terraform.

## Project Structure

| File | Purpose |
| :--- | :--- |
| `backend.tf` | Configures the S3 remote backend with encryption and S3 native state locking (`use_lockfile = true`). |
| `providers.tf` | Pins the `hashicorp/aws` provider (`~> 6.0`) and configures the `eu-north-1` region. |
| `main.tf` | Loads `users.csv`, creates IAM users and login profiles, defines custom IAM policies (including MFA enforcement), and exposes outputs. |
| `groups.tf` | Creates IAM groups (`Education`, `Managers`, `Engineers`), assigns users dynamically based on tags, and attaches policies. |
| `users.csv` | Source inventory of 26 users with `first_name`, `last_name`, `department`, and `job_title` columns. |

## Prerequisites

- **Terraform** `>= 1.10` (required for S3 native lockfile support via `use_lockfile = true`; verified with `v1.17.3`)
- **AWS Provider** `~> 6.0` (verified with `v6.75.0`)
- **AWS CLI** configured with credentials that have permissions to manage IAM users, groups, and policies
- An existing **S3 bucket** matching the backend configuration in `backend.tf` (update `bucket` to your own globally unique bucket name before running `terraform init`)

## What This Configuration Creates

### 1. IAM Users & Login Profiles (`main.tf`)
- Decodes `users.csv` with `csvdecode(file("users.csv"))`.
- Creates an `aws_iam_user` for each entry under the `/users/` path:
  - **Username format:** `lower("${substr(first_name, 0, 1)}${last_name}")` (e.g., `Michael Scott` -> `mscott`)
  - **Tags:** `DisplayName`, `Department`, and `JobTitle`
- Creates an `aws_iam_user_login_profile` for every user with `password_reset_required = true` and a `lifecycle { ignore_changes = [password_length, password_reset_required] }` block so subsequent applies do not reset user passwords.

### 2. IAM Groups & Dynamic Membership (`groups.tf`)
Three IAM groups are created under `/groups/`:

| Group | Selection Filter | Current CSV Matches | Attached Policies |
| :--- | :--- | :--- | :--- |
| `Education` | `Department == "Education"` | `mscott` (1 user) | `example-scoped-s3-ec2-policy`, `ForceMFASelfServicePolicy` |
| `Managers` | `JobTitle` matches regex `Manager\|CEO` | `mscott`, `dschrute`, `rcalifornia`, `jbennett` (4 users) | `manager-oversight-policy`, `ForceMFASelfServicePolicy` |
| `Engineers` | `Department == "Engineering"` | None (0 users) | `engineers-builder-policy`, `ForceMFASelfServicePolicy` |

> **Note:** The remaining 22 users in `users.csv` are provisioned as IAM users with login profiles, but are not placed in any group and have no policies attached.

### 3. Custom IAM Policies (`main.tf`)
- **`example-scoped-s3-ec2-policy`**: Demonstrates separating S3 bucket-level (`s3:ListBucket`) and object-level (`s3:GetObject`) ARNs alongside read-only EC2 `Describe*` permissions.
- **`manager-oversight-policy`**: Grants EC2 read visibility, read access to a reporting bucket prefix, billing/cost/budget visibility, and read-only IAM user/group inspection.
- **`engineers-builder-policy`**: Grants EC2 read access, scoped EC2 instance `Start`/`Stop`/`Reboot`, read/write S3 object management under `app/*`, and scoped Secrets Manager read access (`lab/engineers/*`).
- **`ForceMFASelfServicePolicy`**: Attached to all three groups via `for_each`. Allows users to manage their own password and virtual MFA device, while explicitly denying all other actions (`NotAction`) when `aws:MultiFactorAuthPresent` is `false`.

## Usage

1. Update placeholder values before applying:
   - `backend.tf`: Replace `aws-s3-state-bucket-123` with your own S3 state bucket.
   - `main.tf`: Replace placeholder bucket ARNs (`my-bucket`, `example-bucket-name`, `your-target-bucket`, `your-engineering-bucket`) and the hardcoded account ID (`381904000835`) in `engineers-builder-policy`.

2. Initialize, format, validate, and preview:
   ```bash
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan
   ```

3. Apply and destroy when finished with the lab:
   ```bash
   terraform apply
   terraform destroy
   ```

## Outputs

| Output | Description |
| :--- | :--- |
| `account_id` | Current AWS account ID from `data.aws_caller_identity.current`. |
| `user_names` | List of full names (`"first_name last_name"`) parsed from `users.csv`. |
| `user_passwords` | Marked `sensitive = true`; returns a confirmation message per user noting that passwords must be reset on first login. |

## Security & Best-Practice Notes

- **Prefer IAM Identity Center (SSO) in production:** Long-lived IAM users with console passwords are useful for learning IAM primitives, but AWS recommends [IAM Identity Center](https://aws.amazon.com/iam/identity-center/) and short-lived federated roles for human access in real environments.
- **Protect login profile secrets in state:** Without `pgp_key` on `aws_iam_user_login_profile`, initial passwords are stored in plaintext inside the Terraform state file. Keep your S3 state bucket encrypted with strict bucket policies and restricted access.
- **Watch IAM user paths in policy ARNs:** Because users are created with `path = "/users/"`, their AWS ARN is `arn:aws:iam::<account>:user/users/<username>` rather than `arn:aws:iam::<account>:user/<username>`. Policy resource ARNs using `${aws:username}` must include `/users/` to match.
- **Avoid retired `aws-portal:*` actions:** AWS retired `aws-portal:ViewBilling` and `aws-portal:ViewUsage` in favor of fine-grained `billing:*`, `ce:*`, and `budgets:*` actions.
