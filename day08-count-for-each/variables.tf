variable "buckets_list_names" {
  description = "S3 bucket names using list of strings"
  type        = list(string)
  default     = ["my-tf-test-1", "my-tf-test-2"]
}

variable "buckets_set_names" {
  description = "S3 bucket names using set of strings"
  type        = set(string)
  default     = ["my-tf-test-3", "my-tf-test-4"]
}

variable "environment" {
  type    = string
  default = "dev"
}
