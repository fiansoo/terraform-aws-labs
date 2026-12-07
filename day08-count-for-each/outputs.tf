output "list_bucket_names" {
  value = [for b in aws_s3_bucket.list_buckets : b.bucket]
}

output "set_bucket_names" {
  value = { for k, b in aws_s3_bucket.set_buckets : k => b.bucket }
}

output "list_bucket_ids" {
  value = [for b in aws_s3_bucket.list_buckets : b.id]
}

output "set_bucket_ids" {
  value = { for k, b in aws_s3_bucket.set_buckets : k => b.id }
}
