variable "buckets_list_names" {
  description = "S3 bucket names using list of strings"
  type        = list(string)
  default     = ["my-tf-test-1", "my-tf-test-2"]
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "enable_extra_bucket" {
  type    = bool
  default = true
}
