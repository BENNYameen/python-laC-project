# Baseline "secure" fixture — encrypted EBS volume.

resource "aws_ebs_volume" "good_volume_encrypted" {
  availability_zone = "us-east-1a"
  size              = 40
  encrypted         = true

  tags = {
    Purpose = "whitebox-fixture-encrypted-storage"
  }
}
