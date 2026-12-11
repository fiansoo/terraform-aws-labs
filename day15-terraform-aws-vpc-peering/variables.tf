variable "primary" {
  type    = string
  default = "eu-north-1"
}

variable "secondery" {
  type    = string
  default = "eu-north-1"
}

variable "primary_vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "secondery_vpc_cidr" {
  type    = string
  default = "10.1.0.0/16"
}

