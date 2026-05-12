# Baseline "secure" fixture — private S3 bucket with public access blocked.

resource "aws_s3_bucket" "good_bucket_private" {
  bucket = "whitebox-fixture-private-bucket-placeholder"

  tags = {
    Purpose = "whitebox-fixture-private-storage"
  }
}

resource "aws_s3_bucket_public_access_block" "good_bucket_private" {
  bucket = aws_s3_bucket.good_bucket_private.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "good_bucket_versioning" {
  bucket = aws_s3_bucket.good_bucket_private.id

  versioning_configuration {
    status = "Enabled"
  }
}
