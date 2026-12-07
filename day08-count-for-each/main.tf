resource "aws_s3_bucket" "bucket_1" {
  count         = length(var.buckets_list_names)
  bucket_prefix = var.buckets_list_names[count.index]
  tags = {
    Name        = var.buckets_list_names[count.index]
    Environment = var.environment
    count       = count.index
    ManagedBy   = "terraform"
  }
}

