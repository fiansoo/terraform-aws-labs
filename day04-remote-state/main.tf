resource "aws_s3_bucket" "example" {
  bucket_prefix = "my-tf-test-"
  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}
