locals {
  # 1. Define safe fallback values for every expected key
  default_config = {
    project_name       = "Default Project"
    environment        = "dev"
    instance_size      = "small"
    regions            = ["eu-west-1"]
    ports_csv          = "80,443"
    credit_adjustments = []
    bucket_names       = ["defualt_backet_name"]
  }
}


locals {
  raw_json     = fileexists("./config.json") ? trimspace(file("./config.json")) : ""
  json_content = jsondecode(length(local.raw_json) > 0 ? local.raw_json : "{}")
  content_data = merge(local.default_config, local.json_content)
}

locals {
  project_name  = trim(replace(lower(local.content_data.project_name), " ", "-"), " ")
  Environment   = trim(lower(local.content_data.environment), " ")
  Instance_size = lookup(var.instance_sizes, local.content_data.instance_size, "t2.micro")
  Ports         = split(",", local.content_data.ports_csv)
  Bucket_names  = toset([for name in local.content_data.bucket_names : substr(trim(replace(replace(lower(name), " ", "-"), "_", "-"), " "), 0, 37)])
  Regions       = toset([for name in local.content_data.regions : trim(replace(lower(name), " ", "-"), " ")])
  Total         = sum(local.content_data.credit_adjustments)
  Max           = length(local.content_data.credit_adjustments) > 0 ? max(local.content_data.credit_adjustments...) : 0
  Abs           = [for num in local.content_data.credit_adjustments : abs(num)]
}

locals {
  ports_label     = join("-", local.Ports)
  has_prod_suffix = endswith(try(local.content_data.secret_token_prefix, ""), "-prod")
}

locals {
  created_date = formatdate("YYYY-MM-DD", timestamp())
  tags = merge(
    {
      ManagedBy = "terraform"
      CreatedOn = local.created_date
    },
    {
      Project     = local.project_name
      Environment = local.Environment
    }
  )
}
