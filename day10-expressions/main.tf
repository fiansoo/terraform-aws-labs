resource "aws_s3_bucket" "test_bucket" {
  bucket_prefix = var.environment == "dev" ? "my-bucket-dev-" : "my-bucket-prod-"
  tags = {
    Name        = var.environment == "dev" ? "Dev Bucket" : "Prod Bucket"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket" "buckets" {
  count         = var.enable_extra_bucket ? 2 : 1
  bucket_prefix = var.buckets_list_names[count.index]
  tags = {
    Name        = var.environment == "dev" ? "Dev Bucket" : "Prod Bucket"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "main" {
  bucket = aws_s3_bucket.buckets[0].id

  dynamic "rule" {
    for_each = local.lifecycle_rules
    content {
      id     = rule.value.id
      status = "Enabled"

      filter {
        prefix = rule.value.prefix
      }
      expiration {
        days = rule.value.expiration_days
      }
    }
  }
}
output "buckets_ids" {
  description = "Buckets ids"
  value       = aws_s3_bucket.buckets[*].id
}
