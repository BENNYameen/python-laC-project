# Intentionally vulnerable fixture — unencrypted EBS volume.
# Scanner overlap: Checkov CKV_AWS_* (unencrypted volume), tfsec AWS078, KICS EBS encryption.

resource "aws_ebs_volume" "bad_volume_unencrypted" {
  availability_zone = "us-east-1a"
  size              = 40
  encrypted         = false

  tags = {
    Purpose = "whitebox-fixture-unencrypted-storage"
  }
}
