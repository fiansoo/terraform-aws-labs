locals {
  lifecycle_rules = [
    {
      id              = "expire-logs"
      prefix          = "logs/"
      expiration_days = 30
    },
    {
      id              = "expire-temp"
      prefix          = "tmp/"
      expiration_days = 7
    }
  ]
}
