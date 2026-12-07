resource "aws_s3_bucket" "list_buckets" {
  count         = length(var.buckets_list_names)
  bucket_prefix = var.buckets_list_names[count.index]
  tags = {
    Name        = var.buckets_list_names[count.index]
    Environment = var.environment
    count       = count.index
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket" "set_buckets" {
  for_each      = var.buckets_set_names
  bucket_prefix = each.key
  tags = {
    Name        = each.key
    Environment = var.environment
    BucketType  = "foreach-example"
    ManagedBy   = "terraform"
  }
}

