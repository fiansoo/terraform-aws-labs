variable "buckets_list_names" {
  description = "S3 bucket names using list of strings"
  type        = list(string)
  default     = ["my-tf-test-1", "my-tf-test-2"]
}

variable "resource_tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default = {
    "environment" = "staging"
    "managed_by"  = "terraform"
    "department"  = "devops"
  }
}
variable "environment" {
  type    = string
  default = "dev"
}
