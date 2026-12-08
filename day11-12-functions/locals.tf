locals {
  # 1. Define safe fallback values for every expected key
  default_config = {
    project_name        = "Default Project"
    environment         = "dev"
    instance_size       = "small"
    regions             = ["eu-west-1"]
    ports_csv           = "80,443"
    credit_adjustments  = []
    secret_token_prefix = "app-token-dev"
  }
}


locals {
  raw_json     = fileexists("./config.json") ? trimspace(file("./config.json")) : ""
  json_content = jsondecode(length(local.raw_json) > 0 ? local.raw_json : "{}")
  content_data = merge(local.default_config, local.json_content)
}
