data "aws_caller_identity" "current" {}

output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

locals {
  users = csvdecode(file("users.csv"))
}

output "user_names" {
  value = [for user in local.users : "${user.first_name} ${user.last_name}"]
}

resource "aws_iam_user" "users" {
  for_each = { for user in local.users : user.first_name => user }

  name = lower("${substr(each.value.first_name, 0, 1)}${each.value.last_name}")
  path = "/users/"

  tags = {
    "DisplayName" = "${each.value.first_name} ${each.value.last_name}"
    "Department"  = each.value.department
    "JobTitle"    = each.value.job_title
  }
}

resource "aws_iam_user_login_profile" "users" {
  for_each = aws_iam_user.users

  user                    = each.value.name
  password_reset_required = true

  lifecycle {
    ignore_changes = [
      password_length,
      password_reset_required,
    ]
  }
}

output "user_passwords" {
  value = {
    for user, profile in aws_iam_user_login_profile.users :
    user => "Password created - user must reset on first login"
  }
  sensitive = true
}

resource "aws_iam_policy" "education_scoped_policy" {
  name        = "example-scoped-s3-ec2-policy"
  description = "Example showing separate statements for bucket and object scopes"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListTargetBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = ["arn:aws:s3:::my-bucket"]
      },
      {
        Sid      = "ReadTargetObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["arn:aws:s3:::example-bucket-name/example-prefix/*"]
      },
      {
        Sid    = "ReadEc2Resources"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeVolumes"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_policy" "manager_oversight" {
  name        = "manager-oversight-policy"
  description = "Read visibility for EC2, S3, billing/cost reporting, and team/IAM inspection"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadEc2Resources"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeVolumes"
        ]
        Resource = "*"
      },
      {
        Sid      = "ListManagedBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = ["arn:aws:s3:::your-target-bucket"]
      },
      {
        Sid      = "ReadManagedBucketObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = ["arn:aws:s3:::your-target-bucket/reports/*"]
      },
      {
        Sid    = "ReadBillingAndCost"
        Effect = "Allow"
        Action = [
          "aws-portal:ViewBilling",
          "aws-portal:ViewUsage",
          "ce:GetCostAndUsage",
          "ce:GetCostForecast",
          "budgets:ViewBudget",
          "budgets:DescribeBudgetsForAccount"
        ]
        Resource = "*"
      },
      {
        Sid    = "ReadTeamUsersAndGroups"
        Effect = "Allow"
        Action = [
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:GetGroup",
          "iam:ListAttachedGroupPolicies"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_policy" "engineers_builder" {
  name        = "engineers-builder-policy"
  description = "Scoped builder permissions for EC2, S3, and Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadEc2Metadata"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeVolumes",
          "ec2:DescribeImages"
        ]
        Resource = "*"
      },
      {
        Sid    = "ManageScopedEc2Instances"
        Effect = "Allow"
        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances",
          "ec2:RebootInstances"
        ]
        Resource = [
          "arn:aws:ec2:eu-north-1:381904000835:instance/*"
        ]
      },
      {
        Sid      = "ListEngineeringBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = ["arn:aws:s3:::your-engineering-bucket"]
      },
      {
        Sid    = "ManageEngineeringObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = ["arn:aws:s3:::your-engineering-bucket/app/*"]
      },
      {
        Sid    = "ReadScopedSecrets"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = [
          "arn:aws:secretsmanager:eu-north-1:381904000835:secret:lab/engineers/*"
        ]
      }
    ]
  })
}
resource "aws_iam_group_policy_attachment" "education_attach_policies" {
  group = aws_iam_group.education_scoped_policy

}
