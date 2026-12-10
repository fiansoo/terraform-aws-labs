resource "aws_s3_bucket" "artifact" {
  for_each      = local.Bucket_names
  bucket_prefix = "${each.value}-"
  tags          = local.tags
  lifecycle {
    precondition {
      condition     = length(each.value) > 3 && length("${each.value}-") <= 37 && can(regex("^[a-z0-9-]+$", "${each.value}-"))
      error_message = "Invalida backet name"
    }
  }
}

resource "aws_secretsmanager_secret" "app_config" {
  name = "${local.project_name}-${local.Environment}-config"
  tags = local.tags
}

