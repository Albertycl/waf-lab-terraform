resource "aws_s3_bucket" "static" {
  bucket        = "tf-waf-lab-static-${data.aws_caller_identity.me.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "static" {
  bucket                  = aws_s3_bucket.static.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.static.id
  key          = "static/hello.txt"
  content      = "Hello from S3 through CloudFront"
  content_type = "text/plain"
}
