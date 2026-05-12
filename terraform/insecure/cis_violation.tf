# CIS-aligned *style* misconfigurations for integration testing.
# Overlaps with open-firewall family: second path to "0.0.0.0/0" ingress via
# standalone aws_security_group_rule (some tools emit a second finding).
# Also includes common "hardening" gaps scanners map to CIS-related rules.

resource "aws_security_group" "bad_sg_cis_rdp_open" {
  name        = "fixture-bad-open-rdp"
  description = "Fixture: RDP open to world (overlapping open_firewall with open_security_group.tf)"

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group_rule" "bad_ingress_rdp_world" {
  type              = "ingress"
  security_group_id = aws_security_group.bad_sg_cis_rdp_open.id
  from_port         = 3389
  to_port           = 3389
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "fixture-cis-overlap-rdp-world"
}

resource "aws_s3_bucket" "cis_versioning_off" {
  bucket = "whitebox-fixture-no-versioning"

  tags = {
    Purpose = "fixture-cis-versioning-disabled"
  }
}

resource "aws_s3_bucket_versioning" "cis_versioning_suspended" {
  bucket = aws_s3_bucket.cis_versioning_off.id

  versioning_configuration {
    status = "Suspended"
  }
}

resource "aws_ecr_repository" "cis_image_scan_off" {
  name                 = "whitebox-fixture-ecr"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = false
  }
}

# Duplicate unencrypted-volume signal vs `unencrypted_ebs.tf` — tests KPI
# aggregation / dedupe when the **same canonical metric** appears in multiple files.
resource "aws_ebs_volume" "cis_second_unencrypted_volume" {
  availability_zone = "us-east-1b"
  size              = 8
  encrypted         = false
  tags = {
    Purpose = "fixture-overlap-unencrypted-storage-second-file"
  }
}
