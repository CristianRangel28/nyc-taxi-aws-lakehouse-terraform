locals {
  bucket_name = "nyc-taxi-lakehouse-${var.environment}-crg"
  prefixes = {
    bronze  = "bronze/"
    silver  = "silver/"
    gold    = "gold/"
    scripts = "scripts/"
    athena  = "athena-results/"
  }
}

resource "aws_s3_bucket" "lakehouse" {
  bucket        = local.bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "lakehouse" {
  bucket = aws_s3_bucket.lakehouse.id

  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "prefixes" {
  for_each = local.prefixes

  bucket = aws_s3_bucket.lakehouse.id
  key = each.value
  content = ""
}