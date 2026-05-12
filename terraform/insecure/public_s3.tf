# Intentionally vulnerable fixture — overly permissive S3 posture.
# Modern AWS provider split bucket / public-access / ACL; pattern below keeps
# static semantics scanners expect ("public bucket" / lax public access).

resource "aws_s3_bucket" "bad_bucket_public" {
  bucket = "whitebox-fixture-public-bucket-placeholder"

  tags = {
    Purpose = "whitebox-fixture-public-storage"
  }
}

resource "aws_s3_bucket_public_access_block" "bad_bucket_allow_public" {
  bucket = aws_s3_bucket.bad_bucket_public.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_acl" "bad_bucket_public_read" {
  bucket = aws_s3_bucket.bad_bucket_public.id
  acl    = "public-read"

  depends_on = [aws_s3_bucket_public_access_block.bad_bucket_allow_public]
}
